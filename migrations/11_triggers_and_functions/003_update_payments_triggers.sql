-- ============================================
-- Create triggers and functions for payments
-- ============================================

-- Function to update balances before insert
CREATE OR REPLACE FUNCTION update_payment_balances_before_insert() RETURNS TRIGGER AS $$
DECLARE
    current_customer_balance NUMERIC;
    current_contractor_balance NUMERIC;
    current_driver_balance NUMERIC;
BEGIN
    -- Fetch current balances
    IF NEW.customer_id IS NOT NULL THEN
        SELECT current_balance INTO current_customer_balance FROM customers WHERE customer_id = NEW.customer_id;
        NEW.customer_balance_before := current_customer_balance;
    END IF;

    IF NEW.contractor_id IS NOT NULL THEN
        SELECT current_balance INTO current_contractor_balance FROM contractors WHERE contractor_id = NEW.contractor_id;
        NEW.contractor_balance_before := current_contractor_balance;
    END IF;

    IF NEW.driver_id IS NOT NULL THEN
        SELECT current_balance INTO current_driver_balance FROM drivers WHERE driver_id = NEW.driver_id;
        NEW.driver_balance_before := current_driver_balance;
    END IF;

    RETURN NEW;
END;
$$ LANGUAGE plpgsql;

-- Idempotent trigger creation (before insert)
DO $$
BEGIN
    IF EXISTS (
        SELECT 1 FROM pg_trigger
        WHERE tgname='trg_update_payment_balances_before_insert'
          AND tgrelid='public.payments'::regclass
    ) THEN
        EXECUTE 'DROP TRIGGER trg_update_payment_balances_before_insert ON public.payments';
    END IF;
    EXECUTE 'CREATE TRIGGER trg_update_payment_balances_before_insert BEFORE INSERT ON public.payments FOR EACH ROW EXECUTE FUNCTION update_payment_balances_before_insert()';
END $$;

-- Function to update balances after insert
CREATE OR REPLACE FUNCTION update_payment_balances_after_insert() RETURNS TRIGGER AS $$
BEGIN
    -- Update customer balance
    IF NEW.customer_id IS NOT NULL THEN
        UPDATE customers
        SET current_balance = current_balance - NEW.payment_amount
        WHERE customer_id = NEW.customer_id;
    END IF;

    -- Update contractor balance
    IF NEW.contractor_id IS NOT NULL THEN
        UPDATE contractors
        SET current_balance = current_balance - NEW.payment_amount
        WHERE contractor_id = NEW.contractor_id;
    END IF;

    -- Update driver balance
    IF NEW.driver_id IS NOT NULL THEN
        UPDATE drivers
        SET current_balance = current_balance - NEW.payment_amount
        WHERE driver_id = NEW.driver_id;
    END IF;

    RETURN NEW;
END;
$$ LANGUAGE plpgsql;

-- Idempotent trigger creation (after insert)
DO $$
BEGIN
    IF EXISTS (
        SELECT 1 FROM pg_trigger
        WHERE tgname='trg_update_payment_balances_after_insert'
          AND tgrelid='public.payments'::regclass
    ) THEN
        EXECUTE 'DROP TRIGGER trg_update_payment_balances_after_insert ON public.payments';
    END IF;
    EXECUTE 'CREATE TRIGGER trg_update_payment_balances_after_insert AFTER INSERT ON public.payments FOR EACH ROW EXECUTE FUNCTION update_payment_balances_after_insert()';
END $$;
