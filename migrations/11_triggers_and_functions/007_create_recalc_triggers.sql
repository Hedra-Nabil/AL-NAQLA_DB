-- ============================================
-- Create triggers and functions for recalculation jobs (Enhanced)
-- ============================================

-- Function to log a recalculation job before update or delete
CREATE OR REPLACE FUNCTION log_recalc_job() RETURNS TRIGGER AS $$
DECLARE
    recalc_start_trip_id INTEGER;
    recalc_start_payment_id INTEGER;
    recalc_start_maintenance_id INTEGER;
    v_customer_balance NUMERIC;
    v_contractor_balance NUMERIC;
    v_driver_balance NUMERIC;
    v_vehicle_balance NUMERIC;
    v_vehicle_number TEXT;
BEGIN
    -- Determine table + starting id
    IF TG_TABLE_NAME = 'trips' THEN
        recalc_start_trip_id := OLD.trip_id;
        IF OLD.customer_id IS NOT NULL THEN
            SELECT current_balance INTO v_customer_balance FROM customers WHERE customer_id = OLD.customer_id;
        END IF;
        IF OLD.contractor_id IS NOT NULL THEN
            SELECT current_balance INTO v_contractor_balance FROM contractors WHERE contractor_id = OLD.contractor_id;
        END IF;
        IF OLD.driver_id IS NOT NULL THEN
            SELECT current_balance INTO v_driver_balance FROM drivers WHERE driver_id = OLD.driver_id;
        END IF;
        IF COALESCE(OLD.is_temporary_vehicle,false) = false THEN
            v_vehicle_number := OLD.vehicle_number;
            SELECT vehicle_balance INTO v_vehicle_balance FROM vehicles WHERE vehicle_number = OLD.vehicle_number;
        END IF;
    ELSIF TG_TABLE_NAME = 'payments' THEN
        recalc_start_payment_id := OLD.payment_id;
        IF OLD.customer_id IS NOT NULL THEN
            SELECT current_balance INTO v_customer_balance FROM customers WHERE customer_id = OLD.customer_id;
        END IF;
        IF OLD.contractor_id IS NOT NULL THEN
            SELECT current_balance INTO v_contractor_balance FROM contractors WHERE contractor_id = OLD.contractor_id;
        END IF;
        IF OLD.driver_id IS NOT NULL THEN
            SELECT current_balance INTO v_driver_balance FROM drivers WHERE driver_id = OLD.driver_id;
        END IF;
    ELSIF TG_TABLE_NAME = 'vehicle_maintenances' THEN
        recalc_start_maintenance_id := OLD.id;
        v_vehicle_number := OLD.vehicle_number;
        SELECT vehicle_balance INTO v_vehicle_balance FROM vehicles WHERE vehicle_number = OLD.vehicle_number;
    END IF;

    -- Insert job (one row per change). Could be merged later by an external orchestrator.
    INSERT INTO recalc_jobs (
        status,
        trip_id_start,
        start_trip_id,
        start_payment_id,
        start_maintenance_id,
        current_trip_id,
        current_payment_id,
        current_maintenance_id,
        customer_balance_before,
        contractor_balance_before,
        driver_balance_before,
        vehicle_balance_before,
        created_at
    ) VALUES (
        'pending',
        recalc_start_trip_id,
        recalc_start_trip_id,
        recalc_start_payment_id,
        recalc_start_maintenance_id,
        recalc_start_trip_id,
        recalc_start_payment_id,
        recalc_start_maintenance_id,
        v_customer_balance,
        v_contractor_balance,
        v_driver_balance,
        v_vehicle_balance,
        NOW()
    );

    IF TG_OP = 'DELETE' THEN
        RETURN OLD;
    ELSE
        RETURN NEW;
    END IF;
END;
$$ LANGUAGE plpgsql;

-- Triggers (re-created to ensure latest function definition)
DROP TRIGGER IF EXISTS trg_log_recalc_on_update_trip ON trips;
CREATE TRIGGER trg_log_recalc_on_update_trip
BEFORE UPDATE ON trips
FOR EACH ROW
EXECUTE FUNCTION log_recalc_job();

DROP TRIGGER IF EXISTS trg_log_recalc_on_delete_trip ON trips;
CREATE TRIGGER trg_log_recalc_on_delete_trip
AFTER DELETE ON trips
FOR EACH ROW
EXECUTE FUNCTION log_recalc_job();

DROP TRIGGER IF EXISTS trg_log_recalc_on_update_payment ON payments;
CREATE TRIGGER trg_log_recalc_on_update_payment
BEFORE UPDATE ON payments
FOR EACH ROW
EXECUTE FUNCTION log_recalc_job();

DROP TRIGGER IF EXISTS trg_log_recalc_on_delete_payment ON payments;
CREATE TRIGGER trg_log_recalc_on_delete_payment
AFTER DELETE ON payments
FOR EACH ROW
EXECUTE FUNCTION log_recalc_job();

DROP TRIGGER IF EXISTS trg_log_recalc_on_update_maintenance ON vehicle_maintenances;
CREATE TRIGGER trg_log_recalc_on_update_maintenance
BEFORE UPDATE ON vehicle_maintenances
FOR EACH ROW
EXECUTE FUNCTION log_recalc_job();

DROP TRIGGER IF EXISTS trg_log_recalc_on_delete_maintenance ON vehicle_maintenances;
CREATE TRIGGER trg_log_recalc_on_delete_maintenance
AFTER DELETE ON vehicle_maintenances
FOR EACH ROW
EXECUTE FUNCTION log_recalc_job();
