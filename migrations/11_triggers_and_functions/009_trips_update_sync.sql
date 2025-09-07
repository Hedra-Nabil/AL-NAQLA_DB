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

DROP TRIGGER IF EXISTS trg_trips_after_update_sync ON trips;
CREATE TRIGGER trg_trips_after_update_sync
AFTER UPDATE ON trips
FOR EACH ROW
EXECUTE FUNCTION trips_after_update_sync();
