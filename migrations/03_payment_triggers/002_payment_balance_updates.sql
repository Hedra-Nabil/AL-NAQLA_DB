-- ============================================
-- محفزات تحديث الأرصدة للمدفوعات
-- ============================================

-- 1. محفز تطبيق المدفوعات على الأرصدة
CREATE OR REPLACE FUNCTION trg_apply_payments_to_balances() RETURNS TRIGGER AS $$
DECLARE
    v_delta NUMERIC(14,2);
    v_sign INTEGER := -1; -- المدفوعات تقلل الأرصدة
BEGIN
    -- حساب التغيير في المبلغ
    IF TG_OP = 'INSERT' THEN
        v_delta := COALESCE(NEW.payment_amount, 0) * v_sign;
    ELSIF TG_OP = 'UPDATE' THEN
        v_delta := (COALESCE(NEW.payment_amount, 0) - COALESCE(OLD.payment_amount, 0)) * v_sign;
        IF v_delta = 0 AND COALESCE(NEW.payment_amount, 0) = COALESCE(OLD.payment_amount, 0) THEN
            RETURN NEW;
        END IF;
    ELSIF TG_OP = 'DELETE' THEN
        v_delta := COALESCE(OLD.payment_amount, 0) * -v_sign; -- عكس التخفيض
        PERFORM log_balance_transaction(
            'customer', 
            OLD.customer_id::TEXT,
            'payment_deletion',
            v_delta,
            OLD.customer_id, -- p_customer_id
            NULL, -- p_driver_id
            NULL, -- p_contractor_id
            NULL, -- p_vehicle_number
            OLD.payment_id, -- p_reference_id
            'Payment deletion affecting customer balance' -- p_description
        );
    END IF;

    -- العميل
    IF (CASE WHEN TG_OP = 'DELETE' THEN OLD.customer_id ELSE NEW.customer_id END) IS NOT NULL THEN
        PERFORM log_balance_transaction(
            'customer', 
            (CASE WHEN TG_OP = 'DELETE' THEN OLD.customer_id ELSE NEW.customer_id END)::TEXT,
            'payment',
            v_delta,
            (CASE WHEN TG_OP = 'DELETE' THEN OLD.customer_id ELSE NEW.customer_id END), -- p_customer_id
            NULL, -- p_driver_id
            NULL, -- p_contractor_id
            NULL, -- p_vehicle_number
            (CASE WHEN TG_OP = 'DELETE' THEN OLD.payment_id ELSE NEW.payment_id END), -- p_reference_id
            'Payment applied' -- p_description
        );
    END IF;

    -- السائق
    IF (CASE WHEN TG_OP = 'DELETE' THEN OLD.driver_id ELSE NEW.driver_id END) IS NOT NULL THEN
        PERFORM log_balance_transaction(
            'driver', 
            (CASE WHEN TG_OP = 'DELETE' THEN OLD.driver_id ELSE NEW.driver_id END)::TEXT,
            'driver_payment',
            v_delta,
            NULL, -- p_customer_id
            (CASE WHEN TG_OP = 'DELETE' THEN OLD.driver_id ELSE NEW.driver_id END), -- p_driver_id
            NULL, -- p_contractor_id
            NULL, -- p_vehicle_number
            (CASE WHEN TG_OP = 'DELETE' THEN OLD.payment_id ELSE NEW.payment_id END), -- p_reference_id
            'Payment affecting driver balance' -- p_description
        );
    END IF;

    -- المقاول
    IF (CASE WHEN TG_OP = 'DELETE' THEN OLD.contractor_id ELSE NEW.contractor_id END) IS NOT NULL THEN
        PERFORM log_balance_transaction(
            'contractor', 
            (CASE WHEN TG_OP = 'DELETE' THEN OLD.contractor_id ELSE NEW.contractor_id END)::TEXT,
            'contractor_payment',
            v_delta,
            NULL, -- p_customer_id
            NULL, -- p_driver_id
            (CASE WHEN TG_OP = 'DELETE' THEN OLD.contractor_id ELSE NEW.contractor_id END), -- p_contractor_id
            NULL, -- p_vehicle_number
            (CASE WHEN TG_OP = 'DELETE' THEN OLD.payment_id ELSE NEW.payment_id END), -- p_reference_id
            'Payment affecting contractor balance' -- p_description
        );
    END IF;

    RETURN COALESCE(NEW, OLD);
END;
$$ LANGUAGE plpgsql;

CREATE TRIGGER trg_apply_payments_to_balances 
    AFTER INSERT OR DELETE OR UPDATE 
    ON payments 
    FOR EACH ROW 
    EXECUTE FUNCTION trg_apply_payments_to_balances();