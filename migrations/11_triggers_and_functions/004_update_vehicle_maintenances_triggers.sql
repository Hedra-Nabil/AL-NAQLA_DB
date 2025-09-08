-- ============================================
-- Create triggers and functions for vehicle_maintenances
-- ============================================

-- Function to update vehicle balances before insert
CREATE OR REPLACE FUNCTION update_vehicle_maintenance_balances_before_insert() RETURNS TRIGGER AS $$
DECLARE
    current_vehicle_balance NUMERIC;
BEGIN
    -- Fetch current vehicle balance
    SELECT vehicle_balance INTO current_vehicle_balance FROM vehicles WHERE vehicle_number = NEW.vehicle_number;
    NEW.vehicle_balance_before := current_vehicle_balance;

    RETURN NEW;
END;
$$ LANGUAGE plpgsql;

-- Idempotent trigger creation (before insert)
DO $$
BEGIN
    IF EXISTS (
        SELECT 1 FROM pg_trigger
        WHERE tgname='trg_update_vehicle_maintenance_balances_before_insert'
          AND tgrelid='public.vehicle_maintenances'::regclass
    ) THEN
        EXECUTE 'DROP TRIGGER trg_update_vehicle_maintenance_balances_before_insert ON public.vehicle_maintenances';
    END IF;
    EXECUTE 'CREATE TRIGGER trg_update_vehicle_maintenance_balances_before_insert BEFORE INSERT ON public.vehicle_maintenances FOR EACH ROW EXECUTE FUNCTION update_vehicle_maintenance_balances_before_insert()';
END $$;

-- Function to update vehicle balances after insert
CREATE OR REPLACE FUNCTION update_vehicle_maintenance_balances_after_insert() RETURNS TRIGGER AS $$
BEGIN
    -- Update vehicle balance
    UPDATE vehicles
    SET vehicle_balance = vehicle_balance - NEW.total_cost
    WHERE vehicle_number = NEW.vehicle_number;

    -- Insert into vehicle_balance_history
    INSERT INTO vehicle_balance_history (vehicle_number, reference_type, reference_id, amount, balance_before, balance_after, note)
    VALUES (NEW.vehicle_number, 'maintenance', NEW.id, -NEW.total_cost, NEW.vehicle_balance_before, NEW.vehicle_balance_after, 'Maintenance cost');

    RETURN NEW;
END;
$$ LANGUAGE plpgsql;

-- Idempotent trigger creation (after insert)
DO $$
BEGIN
    IF EXISTS (
        SELECT 1 FROM pg_trigger
        WHERE tgname='trg_update_vehicle_maintenance_balances_after_insert'
          AND tgrelid='public.vehicle_maintenances'::regclass
    ) THEN
        EXECUTE 'DROP TRIGGER trg_update_vehicle_maintenance_balances_after_insert ON public.vehicle_maintenances';
    END IF;
    EXECUTE 'CREATE TRIGGER trg_update_vehicle_maintenance_balances_after_insert AFTER INSERT ON public.vehicle_maintenances FOR EACH ROW EXECUTE FUNCTION update_vehicle_maintenance_balances_after_insert()';
END $$;
