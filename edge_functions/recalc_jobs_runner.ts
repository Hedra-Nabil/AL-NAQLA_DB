import { createClient } from '@supabase/supabase-js';

const supabase = createClient(Deno.env.get("SUPABASE_URL")!, Deno.env.get("SUPABASE_SERVICE_ROLE_KEY")!);

// وظيفة مساعدة لتحديث كل الأرصدة
async function updateAllFinalBalances(trip_id: number) {
  const { data: trip, error: tripError } = await supabase
    .from('trips')
    .select('customer_id, driver_id, contractor_id, vehicle_number')
    .eq('trip_id', trip_id)
    .single();

  if (tripError) throw tripError;

  const results: Array<{ entity: string; id: number | string; balance: number; error?: string }> = [];

  // تحديث أرصدة العملاء
  if (trip.customer_id) {
    const finalBalance = await getFinalBalance('customer', trip.customer_id);
    const { error } = await supabase.rpc('update_final_balances', {
      p_entity_type: 'customer',
      p_entity_id: trip.customer_id,
      p_balance: finalBalance,
    });
    results.push({
      entity: 'customer',
      id: trip.customer_id,
      balance: finalBalance,
      error: error?.message,
    });
  }

  // تحديث أرصدة السائقين
  if (trip.driver_id) {
    const finalBalance = await getFinalBalance('driver', trip.driver_id);
    const { error } = await supabase.rpc('update_final_balances', {
      p_entity_type: 'driver',
      p_entity_id: trip.driver_id,
      p_balance: finalBalance,
    });
    results.push({
      entity: 'driver',
      id: trip.driver_id,
      balance: finalBalance,
      error: error?.message,
    });
  }

  // تحديث أرصدة المقاولين
  if (trip.contractor_id) {
    const finalBalance = await getFinalBalance('contractor', trip.contractor_id);
    const { error } = await supabase.rpc('update_final_balances', {
      p_entity_type: 'contractor',
      p_entity_id: trip.contractor_id,
      p_balance: finalBalance,
    });
    results.push({
      entity: 'contractor',
      id: trip.contractor_id,
      balance: finalBalance,
      error: error?.message,
    });
  }

  // تحديث أرصدة المركبات
  if (trip.vehicle_number) {
    const finalBalance = await getFinalBalance('vehicle', trip.vehicle_number);
    const { error } = await supabase.rpc('update_final_balances', {
      p_entity_type: 'vehicle',
      p_entity_id: trip.vehicle_number,
      p_balance: finalBalance,
    });
    results.push({
      entity: 'vehicle',
      id: trip.vehicle_number,
      balance: finalBalance,
      error: error?.message,
    });
  }

  return results;
}

// وظيفة مساعدة تجلب الرصيد النهائي
async function getFinalBalance(entityType: string, entityId: number | string): Promise<number> {
  const { data, error } = await supabase.rpc('get_final_balance', {
    p_entity_type: entityType,
    p_entity_id: entityId,
  });
  if (error) throw error;
  return data || 0;
}

// وظيفة مساعدة لإدارة جدول recalc_jobs
async function manageRecalcJob(trip_id) {
  let job;

  // التحقق من وجود عملية قيد التنفيذ أو معلقة
  const { data: existingJob, error: fetchError } = await supabase
    .from('recalc_jobs')
    .select('*')
    .in('status', ['pending', 'in_progress'])
    .single();

  if (fetchError && fetchError.code !== 'PGRST116') throw fetchError; // إذا لم يكن هناك سجل موجود

  if (existingJob) {
    job = existingJob;
  } else {
    // إنشاء سجل جديد إذا لم يكن هناك عملية قيد التنفيذ
    const { data: newJob, error: insertError } = await supabase
      .from('recalc_jobs')
      .insert({
        trip_id_start: trip_id,
        status: 'pending',
        created_at: new Date().toISOString(),
      })
      .select()
      .single();

    if (insertError) throw insertError;
    job = newJob;
  }

  return job;
}

// تحديث حالة العملية
async function updateRecalcJob(job_id, updates) {
  const { error } = await supabase
    .from('recalc_jobs')
    .update(updates)
    .eq('job_id', job_id);

  if (error) throw error;
}

// تعريف Deno إذا لم يكن موجودًا
if (typeof Deno === 'undefined') {
  globalThis.Deno = {};
}

// الـ Edge Function الرئيسية
Deno.serve(async (req) => {
  let job; // تعريف job في النطاق الأعلى لتجنب الأخطاء
  try {
    const { trip_id } = await req.json();
    if (!trip_id) {
      return new Response(
        JSON.stringify({
          error: "trip_id is required",
        }),
        {
          status: 400,
          headers: {
            "Content-Type": "application/json",
          },
        }
      );
    }

    // إدارة العملية
    job = await manageRecalcJob(trip_id);

    // تحديث حالة العملية إلى in_progress
    await updateRecalcJob(job.job_id, { status: 'in_progress' });

    // 1. التحقق من الأرصدة
    const { data: verification, error: verifyError } = await supabase.rpc("verify_and_correct_balances", {
      p_trip_id: job.last_processed_trip_id || job.trip_id_start,
    });
    if (verifyError) throw verifyError;

    // 2. إعادة حساب الرحلات اللاحقة
    let hasMore = true;
    let batchCount = 0;
    let lastTripId = job.last_processed_trip_id || job.trip_id_start;
    while (hasMore) {
      batchCount++;
      const { data, error } = await supabase.rpc("recalculate_all_from_trip_batch", {
        p_trip_id: lastTripId,
        p_limit: 30,
      });
      if (error) throw error;
      const updatedCount = data?.[0]?.updated_count ?? 0;
      const newLastTripId = data?.[0]?.last_trip_id ?? lastTripId;
      if (updatedCount === 0) {
        hasMore = false;
      } else {
        lastTripId = newLastTripId;
        await updateRecalcJob(job.job_id, { last_processed_trip_id: lastTripId });
      }
    }

    // 3. تحديث الأرصدة النهائية
    const balanceUpdates = await updateAllFinalBalances(trip_id);

    // تحديث حالة العملية إلى completed
    await updateRecalcJob(job.job_id, { status: 'completed', updated_at: new Date().toISOString() });

    return new Response(
      JSON.stringify({
        success: true,
        verification: verification,
        batches: batchCount,
        balance_updates: balanceUpdates,
      }),
      {
        status: 200,
        headers: {
          "Content-Type": "application/json",
        },
      }
    );
  } catch (err) {
    // تحديث حالة العملية إلى failed في حالة حدوث خطأ
    if (job?.job_id) {
      await updateRecalcJob(job.job_id, { status: 'failed', updated_at: new Date().toISOString() });
    }

    return new Response(
      JSON.stringify({
        error: err.message,
      }),
      {
        status: 500,
        headers: {
          "Content-Type": "application/json",
        },
      }
    );
  }
});

// Generalized batch processing for multiple entity types
Deno.serve(async (req) => {
  let job; // Define job in the outer scope to handle errors
  try {
    const { entity_type } = await req.json();
    if (!entity_type) {
      return new Response(
        JSON.stringify({
          error: "entity_type is required",
        }),
        {
          status: 400,
          headers: {
            "Content-Type": "application/json",
          },
        }
      );
    }

    // Fetch the job from recalc_jobs
    const { data: jobData, error: jobError } = await supabase
      .from('recalc_jobs')
      .select('*')
      .eq('entity_type', entity_type)
      .eq('status', 'in_progress')
      .single();

    if (jobError) throw jobError;
    job = jobData;

    let lastId = job.last_processed_id || 0;

    while (true) {
      const { data, error } = await supabase.rpc('process_entity_batch', {
        p_entity_type: entity_type,
        p_last_id: lastId,
        p_limit: 30,
      });

      if (error) throw error;

      const updatedCount = data?.[0]?.updated_count ?? 0;
      const newLastId = data?.[0]?.last_id ?? lastId;

      if (updatedCount === 0) {
        break; // Processing complete
      }

      lastId = newLastId;

      // Update progress in recalc_jobs
      await supabase
        .from('recalc_jobs')
        .update({ last_processed_id: lastId, processed_count: job.processed_count + updatedCount })
        .eq('job_id', job.job_id);
    }

    // Mark job as completed
    await supabase
      .from('recalc_jobs')
      .update({ status: 'completed', updated_at: new Date().toISOString() })
      .eq('job_id', job.job_id);

    return new Response(
      JSON.stringify({
        success: true,
        message: `Recalculation completed for entity type: ${entity_type}`,
      }),
      {
        status: 200,
        headers: {
          "Content-Type": "application/json",
        },
      }
    );
  } catch (err) {
    // Mark job as failed in case of error
    if (job?.job_id) {
      await supabase
        .from('recalc_jobs')
        .update({ status: 'failed', updated_at: new Date().toISOString() })
        .eq('job_id', job.job_id);
    }

    return new Response(
      JSON.stringify({
        error: err.message,
      }),
      {
        status: 500,
        headers: {
          "Content-Type": "application/json",
        },
      }
    );
  }
});
