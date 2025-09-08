-- ============================================
-- Trips AFTER UPDATE sync back to transport_costs (driver_fare / advance_payment)
-- Relies on existing BEFORE UPDATE trigger that logs recalc job.
-- ============================================

CREATE OR REPLACE FUNCTION trips_after_update_sync() RETURNS TRIGGER AS $$
BEGIN
    -- Only act if values changed
    IF (NEW.driver_fare IS DISTINCT FROM OLD.driver_fare) THEN
        UPDATE transport_costs
        SET driver_cost = NEW.driver_fare
        WHERE trip_id = NEW.trip_id;
    END IF;

    IF (NEW.advance_payment IS DISTINCT FROM OLD.advance_payment) THEN
        UPDATE transport_costs
        SET advance = NEW.advance_payment
        WHERE trip_id = NEW.trip_id;
    END IF;

    RETURN NEW;
END;
$$ LANGUAGE plpgsql;

-- Idempotent trigger creation for after update sync
DO $$
BEGIN
    IF EXISTS (
        SELECT 1 FROM pg_trigger
        WHERE tgname='trg_trips_after_update_sync'
          AND tgrelid='public.trips'::regclass
    ) THEN
        EXECUTE 'DROP TRIGGER trg_trips_after_update_sync ON public.trips';
    END IF;
    EXECUTE 'CREATE TRIGGER trg_trips_after_update_sync AFTER UPDATE ON public.trips FOR EACH ROW EXECUTE FUNCTION trips_after_update_sync()';
END $$;
