-- ============================================
-- Balance history logging for trips / payments / maintenances
-- Does NOT affect balances; only records deltas after main financial trigger.
-- ============================================

-- Helper function to insert balance history rows for a trip AFTER financial application
CREATE OR REPLACE FUNCTION trip_insert_balance_history() RETURNS TRIGGER AS $$
DECLARE
    v_delta NUMERIC;
    v_desc TEXT;
    diff_contractor_id INT;
BEGIN
    -- Customer
    IF NEW.customer_id IS NOT NULL AND NEW.customer_balance_before IS NOT NULL AND NEW.customer_balance_after IS NOT NULL THEN
        v_delta := NEW.customer_balance_after - NEW.customer_balance_before;
        IF v_delta <> 0 THEN
            v_desc := format('Trip %s impact on customer %s', NEW.trip_id, NEW.customer_id);
            INSERT INTO balance_history (customer_id, transaction_type, reference_id, amount, balance_before, balance_after, description, created_at, entity_type, entity_id)
            VALUES (NEW.customer_id, 'trip', NEW.trip_id, v_delta, NEW.customer_balance_before, NEW.customer_balance_after, v_desc, NOW(), 'customer', NEW.customer_id::text);
        END IF;
    END IF;

    -- Contractor
    IF NEW.contractor_id IS NOT NULL AND NEW.contractor_balance_before IS NOT NULL AND NEW.contractor_balance_after IS NOT NULL THEN
        v_delta := NEW.contractor_balance_after - NEW.contractor_balance_before;
        IF v_delta <> 0 THEN
            v_desc := format('Trip %s impact on contractor %s', NEW.trip_id, NEW.contractor_id);
            INSERT INTO balance_history (contractor_id, transaction_type, reference_id, amount, balance_before, balance_after, description, created_at, entity_type, entity_id)
            VALUES (NEW.contractor_id, 'trip', NEW.trip_id, v_delta, NEW.contractor_balance_before, NEW.contractor_balance_after, v_desc, NOW(), 'contractor', NEW.contractor_id::text);
        END IF;
    END IF;

    -- Driver
    IF NEW.driver_id IS NOT NULL AND NEW.driver_balance_before IS NOT NULL AND NEW.driver_balance_after IS NOT NULL THEN
        v_delta := NEW.driver_balance_after - NEW.driver_balance_before;
        IF v_delta <> 0 THEN
            v_desc := format('Trip %s impact on driver %s', NEW.trip_id, NEW.driver_id);
            INSERT INTO balance_history (driver_id, transaction_type, reference_id, amount, balance_before, balance_after, description, created_at, entity_type, entity_id)
            VALUES (NEW.driver_id, 'trip', NEW.trip_id, v_delta, NEW.driver_balance_before, NEW.driver_balance_after, v_desc, NOW(), 'driver', NEW.driver_id::text);
        END IF;
    END IF;

    -- Vehicle (only if not temporary)
    IF COALESCE(NEW.is_temporary_vehicle,true) = false AND NEW.vehicle_balance_before IS NOT NULL AND NEW.vehicle_balance_after IS NOT NULL THEN
        v_delta := NEW.vehicle_balance_after - NEW.vehicle_balance_before;
        IF v_delta <> 0 THEN
            v_desc := format('Trip %s impact on vehicle %s', NEW.trip_id, NEW.vehicle_number);
            INSERT INTO balance_history (vehicle_number, transaction_type, reference_id, amount, balance_before, balance_after, description, created_at, entity_type, entity_id)
            VALUES (NEW.vehicle_number, 'trip', NEW.trip_id, v_delta, NEW.vehicle_balance_before, NEW.vehicle_balance_after, v_desc, NOW(), 'vehicle', NEW.vehicle_number);
        END IF;
    END IF;

    -- Balance addition diff contractor
    IF NEW.balance_addition IS NOT NULL AND NEW.balance_addition <> 0 THEN
        SELECT value::int INTO diff_contractor_id FROM app_settings WHERE key='extra_diff_contractor_id' LIMIT 1;
        IF diff_contractor_id IS NOT NULL AND NEW.balance_addition_before IS NOT NULL AND NEW.balance_addition_after IS NOT NULL THEN
            v_delta := NEW.balance_addition_after - NEW.balance_addition_before;
            IF v_delta <> 0 THEN
                v_desc := format('Trip %s balance addition contractor %s', NEW.trip_id, diff_contractor_id);
                INSERT INTO balance_history (contractor_id, transaction_type, reference_id, amount, balance_before, balance_after, description, created_at, entity_type, entity_id)
                VALUES (diff_contractor_id, 'balance_addition', NEW.trip_id, v_delta, NEW.balance_addition_before, NEW.balance_addition_after, v_desc, NOW(), 'contractor', diff_contractor_id::text);
            END IF;
        END IF;
    END IF;

    RETURN NEW;
END;
$$ LANGUAGE plpgsql;

DO $$
BEGIN
    IF EXISTS (
        SELECT 1 FROM pg_trigger WHERE tgname='trg_trip_insert_balance_history' AND tgrelid='public.trips'::regclass) THEN
        EXECUTE 'DROP TRIGGER trg_trip_insert_balance_history ON public.trips';
    END IF;
    EXECUTE 'CREATE TRIGGER trg_trip_insert_balance_history AFTER INSERT ON public.trips FOR EACH ROW EXECUTE FUNCTION trip_insert_balance_history()';
END $$;

-- Payments balance history
CREATE OR REPLACE FUNCTION payment_insert_balance_history() RETURNS TRIGGER AS $$
DECLARE v_delta NUMERIC; v_desc TEXT; BEGIN
    IF NEW.customer_id IS NOT NULL AND NEW.customer_balance_before IS NOT NULL AND NEW.customer_balance_after IS NOT NULL THEN
        v_delta := NEW.customer_balance_after - NEW.customer_balance_before; IF v_delta <> 0 THEN
            v_desc := format('Payment %s impact customer %s', NEW.payment_id, NEW.customer_id);
            INSERT INTO balance_history (customer_id, transaction_type, reference_id, amount, balance_before, balance_after, description, created_at, entity_type, entity_id)
            VALUES (NEW.customer_id,'payment',NEW.payment_id,v_delta,NEW.customer_balance_before,NEW.customer_balance_after,v_desc,NOW(),'customer', NEW.customer_id::text);
        END IF; END IF;
    IF NEW.contractor_id IS NOT NULL AND NEW.contractor_balance_before IS NOT NULL AND NEW.contractor_balance_after IS NOT NULL THEN
        v_delta := NEW.contractor_balance_after - NEW.contractor_balance_before; IF v_delta <> 0 THEN
            v_desc := format('Payment %s impact contractor %s', NEW.payment_id, NEW.contractor_id);
            INSERT INTO balance_history (contractor_id, transaction_type, reference_id, amount, balance_before, balance_after, description, created_at, entity_type, entity_id)
            VALUES (NEW.contractor_id,'payment',NEW.payment_id,v_delta,NEW.contractor_balance_before,NEW.contractor_balance_after,v_desc,NOW(),'contractor', NEW.contractor_id::text);
        END IF; END IF;
    IF NEW.driver_id IS NOT NULL AND NEW.driver_balance_before IS NOT NULL AND NEW.driver_balance_after IS NOT NULL THEN
        v_delta := NEW.driver_balance_after - NEW.driver_balance_before; IF v_delta <> 0 THEN
            v_desc := format('Payment %s impact driver %s', NEW.payment_id, NEW.driver_id);
            INSERT INTO balance_history (driver_id, transaction_type, reference_id, amount, balance_before, balance_after, description, created_at, entity_type, entity_id)
            VALUES (NEW.driver_id,'payment',NEW.payment_id,v_delta,NEW.driver_balance_before,NEW.driver_balance_after,v_desc,NOW(),'driver', NEW.driver_id::text);
        END IF; END IF;
    RETURN NEW; END; $$ LANGUAGE plpgsql;

DO $$
BEGIN
    IF EXISTS (
        SELECT 1 FROM pg_trigger WHERE tgname='trg_payment_insert_balance_history' AND tgrelid='public.payments'::regclass) THEN
        EXECUTE 'DROP TRIGGER trg_payment_insert_balance_history ON public.payments';
    END IF;
    EXECUTE 'CREATE TRIGGER trg_payment_insert_balance_history AFTER INSERT ON public.payments FOR EACH ROW EXECUTE FUNCTION payment_insert_balance_history()';
END $$;

-- Vehicle maintenance history (already vehicle_balance_history exists, here generic balance_history)
CREATE OR REPLACE FUNCTION maintenance_insert_balance_history() RETURNS TRIGGER AS $$
DECLARE v_delta NUMERIC; v_desc TEXT; BEGIN
    IF NEW.vehicle_balance_before IS NOT NULL AND NEW.vehicle_balance_after IS NOT NULL THEN
        v_delta := NEW.vehicle_balance_after - NEW.vehicle_balance_before; IF v_delta <> 0 THEN
            v_desc := format('Maintenance %s impact vehicle %s', NEW.id, NEW.vehicle_number);
            INSERT INTO balance_history (vehicle_number, transaction_type, reference_id, amount, balance_before, balance_after, description, created_at, entity_type, entity_id)
            VALUES (NEW.vehicle_number,'maintenance',NEW.id,v_delta,NEW.vehicle_balance_before,NEW.vehicle_balance_after,v_desc,NOW(),'vehicle', NEW.vehicle_number);
        END IF; END IF;
    RETURN NEW; END; $$ LANGUAGE plpgsql;

DO $$
BEGIN
    IF EXISTS (
        SELECT 1 FROM pg_trigger WHERE tgname='trg_maintenance_insert_balance_history' AND tgrelid='public.vehicle_maintenances'::regclass) THEN
        EXECUTE 'DROP TRIGGER trg_maintenance_insert_balance_history ON public.vehicle_maintenances';
    END IF;
    EXECUTE 'CREATE TRIGGER trg_maintenance_insert_balance_history AFTER INSERT ON public.vehicle_maintenances FOR EACH ROW EXECUTE FUNCTION maintenance_insert_balance_history()';
END $$;
