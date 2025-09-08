-- DEPRECATED MIGRATION PLACEHOLDER
-- This generalized recalculation approach has been superseded by the
-- engine implemented in: migrations/11_triggers_and_functions/008_recalc_engine.sql
-- The original script attempted to add NOT NULL columns and reference generic IDs
-- that don't match current schema (trips.trip_id, payments.payment_id, etc.).
-- To keep migration ordering intact and avoid failures, we replace it with a no-op.

BEGIN;
DO $$
BEGIN
    RAISE NOTICE 'Skipping deprecated migration 10_generalized_recalc (replaced by new recalculation engine).';
END $$;
COMMIT;
