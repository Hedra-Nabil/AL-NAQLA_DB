// Edge function: Recalculate balances using run_recalc_loop
// POST { job_id?: number, trip_id_start?: number }

import { createClient } from '@supabase/supabase-js';

const supabase = createClient(
  Deno.env.get('SUPABASE_URL')!,
  Deno.env.get('SUPABASE_SERVICE_ROLE_KEY')!
);

Deno.serve(async (req) => {
  try {
    if (req.method !== 'POST') {
      return new Response(JSON.stringify({ error: 'POST only' }), { status: 405 });
    }

    const body = await req.json().catch(() => ({}));
    const { job_id, trip_id_start } = body;

    let targetJobId = job_id;

    if (!targetJobId) {
      const base: any = { status: 'pending', created_at: new Date().toISOString() };
      if (trip_id_start) base.start_trip_id = trip_id_start;
      const { data: job, error: jobErr } = await supabase
        .from('recalc_jobs')
        .insert(base)
        .select()
        .single();
      if (jobErr) return new Response(JSON.stringify({ error: jobErr.message }), { status: 400 });
      targetJobId = job.job_id;
    }

    const { data: status, error: rpcErr } = await supabase.rpc('run_recalc_loop', {
      p_job_id: targetJobId,
      p_batch_size: 30,
      p_max_loops: 200,
    });
    if (rpcErr) return new Response(JSON.stringify({ error: rpcErr.message }), { status: 500 });

    return new Response(JSON.stringify({ job_id: targetJobId, status }), { status: 200 });
  } catch (e) {
    return new Response(JSON.stringify({ error: 'Unhandled', detail: String(e) }), { status: 500 });
  }
});
