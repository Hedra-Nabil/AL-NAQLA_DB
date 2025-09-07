-- ============================================
-- Create triggers and functions for transport_costs
-- ============================================

-- Function to synchronize driver_cost and advance with trips
CREATE OR REPLACE FUNCTION sync_transport_costs_with_trips() RETURNS TRIGGER AS $$
BEGIN
    -- Sync driver_cost with driver_fare in trips
    IF TG_OP = 'INSERT' OR TG_OP = 'UPDATE' THEN
        UPDATE trips
        SET driver_fare = NEW.driver_cost
        WHERE trip_id = NEW.trip_id;
    END IF;

    -- Sync advance with advance_payment in trips
    IF TG_OP = 'INSERT' OR TG_OP = 'UPDATE' THEN
        UPDATE trips
        SET advance_payment = NEW.advance
        WHERE trip_id = NEW.trip_id;
    END IF;

    RETURN NEW;
END;
$$ LANGUAGE plpgsql;

-- Trigger to synchronize transport_costs with trips
CREATE TRIGGER trg_sync_transport_costs
AFTER INSERT OR UPDATE ON transport_costs
FOR EACH ROW
EXECUTE FUNCTION sync_transport_costs_with_trips();
