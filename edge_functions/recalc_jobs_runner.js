import { createClient } from 'npm:@supabase/supabase-js@2';

const supabase = createClient(Deno.env.get("SUPABASE_URL"), Deno.env.get("SUPABASE_SERVICE_ROLE_KEY"));

// وظيفة مساعدة لتحديث كل الأرصدة
async function updateAllFinalBalances(trip_id) {
  const { data: trip, error: tripError } = await supabase.from('trips').select('customer_id, driver_id, contractor_id, vehicle_number').eq('trip_id', trip_id).single();
  if (tripError) throw tripError;
  const results = [];

  // تحديث أرصدة العملاء
  if (trip.customer_id) {
    const finalBalance = await getFinalBalance('customer', trip.customer_id);
    const { error } = await supabase.rpc('update_final_balances', {
      p_entity_type: 'customer',
      p_entity_id: trip.customer_id,
      p_balance: finalBalance
    });
    results.push({
      entity: 'customer',
      id: trip.customer_id,
      balance: finalBalance,
      error: error?.message
    });
  }

  // تحديث أرصدة السائقين
  if (trip.driver_id) {
    const finalBalance = await getFinalBalance('driver', trip.driver_id);
    const { error } = await supabase.rpc('update_final_balances', {
      p_entity_type: 'driver',
      p_entity_id: trip.driver_id,
      p_balance: finalBalance
    });
    results.push({
      entity: 'driver',
      id: trip.driver_id,
      balance: finalBalance,
      error: error?.message
    });
  }

  // تحديث أرصدة المقاولين
  if (trip.contractor_id) {
    const finalBalance = await getFinalBalance('contractor', trip.contractor_id);
    const { error } = await supabase.rpc('update_final_balances', {
      p_entity_type: 'contractor',
      p_entity_id: trip.contractor_id,
      p_balance: finalBalance
    });
    results.push({
      entity: 'contractor',
      id: trip.contractor_id,
      balance: finalBalance,
      error: error?.message
    });
  }

  // تحديث أرصدة المركبات
  if (trip.vehicle_number) {
    const finalBalance = await getFinalBalance('vehicle', trip.vehicle_number);
    const { error } = await supabase.rpc('update_final_balances', {
      p_entity_type: 'vehicle',
      p_entity_id: trip.vehicle_number,
      p_balance: finalBalance
    });
    results.push({
      entity: 'vehicle',
      id: trip.vehicle_number,
      balance: finalBalance,
      error: error?.message
    });
  }

  return results;
}

// وظيفة مساعدة تجلب الرصيد النهائي
async function getFinalBalance(entityType, entityId) {
  const { data, error } = await supabase.rpc('get_final_balance', {
    p_entity_type: entityType,
    p_entity_id: entityId
  });
  if (error) throw error;
  return data || 0;
}

// الـ Edge Function الرئيسية
Deno.serve(async (req) => {
  try {
    const { trip_id } = await req.json();
    if (!trip_id) {
      return new Response(JSON.stringify({
        error: "trip_id is required"
      }), {
        status: 400,
        headers: {
          "Content-Type": "application/json"
        }
      });
    }

    // 1. التحقق من الأرصدة
    const { data: verification, error: verifyError } = await supabase.rpc("verify_and_correct_balances", {
      p_trip_id: trip_id
    });
    if (verifyError) throw verifyError;

    // 2. إعادة حساب الرحلات اللاحقة
    let hasMore = true;
    let batchCount = 0;
    let lastTripId = trip_id;
    while (hasMore) {
      batchCount++;
      const { data, error } = await supabase.rpc("recalculate_all_from_trip_batch", {
        p_trip_id: lastTripId,
        p_limit: 20
      });
      if (error) throw error;
      const updatedCount = data?.[0]?.updated_count ?? 0;
      const newLastTripId = data?.[0]?.last_trip_id ?? lastTripId;
      if (updatedCount === 0) {
        hasMore = false;
      } else {
        lastTripId = newLastTripId;
      }
    }

    // 3. تحديث الأرصدة النهائية
    const balanceUpdates = await updateAllFinalBalances(trip_id);

    return new Response(JSON.stringify({
      success: true,
      verification: verification,
      batches: batchCount,
      balance_updates: balanceUpdates
    }), {
      status: 200,
      headers: {
        "Content-Type": "application/json"
      }
    });
  } catch (err) {
    return new Response(JSON.stringify({
      error: err.message
    }), {
      status: 500,
      headers: {
        "Content-Type": "application/json"
      }
    });
  }
});
