-- ============================================
-- Add unified chronological progress columns to recalc_jobs (idempotent)
-- last_event_created_at / last_event_type / last_event_id
-- Enables recalculation ordered by created_at across trips, payments, maintenances.
DO $$
DECLARE
    rec RECORD;
BEGIN
    FOR rec IN SELECT 'last_event_created_at timestamptz' AS def UNION ALL
                       SELECT 'last_event_type text' UNION ALL
                       SELECT 'last_event_id integer'
    LOOP
        BEGIN
            EXECUTE format('ALTER TABLE public.recalc_jobs ADD COLUMN %s', rec.def);
        EXCEPTION WHEN duplicate_column THEN
            -- ignore
            NULL;
        END;
    END LOOP;
END $$;

SELECT 'event progress columns ensured' AS status;
