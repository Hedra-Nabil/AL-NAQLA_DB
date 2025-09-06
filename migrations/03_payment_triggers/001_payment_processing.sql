-- ============================================
-- محفزات معالجة المدفوعات
-- ============================================

-- 1. محفز تحديث الأرصدة عند الدفع
CREATE OR REPLACE FUNCTION trg_apply_payment_balances() RETURNS TRIGGER AS \$\$
DECLARE
    v_amount NUMERIC(14,2);
BEGIN
    -- تحديد المبلغ بناء على نوع العملية
    IF TG_OP = 'INSERT' THEN
        v_amount := COALESCE(NEW.payment_amount, 0);
    ELSIF TG_OP = 'UPDATE' THEN
        v_amount := COALESCE(NEW.payment_amount, 0) - COALESCE(OLD.payment_amount, 0);
    ELSIF TG_OP = 'DELETE' THEN
        v_amount := -COALESCE(OLD.payment_amount, 0); -- إلغاء الدفع
    END IF;
    
    -- إذا لم يكن هناك تغيير لا نفعل شيء
    IF v_amount = 0 THEN 
        RETURN COALESCE(NEW, OLD); 
    END IF;
    
    -- العميل
    IF (CASE WHEN TG_OP = 'DELETE' THEN OLD.customer_id ELSE NEW.customer_id END) IS NOT NULL THEN
        PERFORM log_balance_transaction(
            'customer', 
            (CASE WHEN TG_OP = 'DELETE' THEN OLD.customer_id ELSE NEW.customer_id END)::TEXT,
            'payment',
            -v_amount, -- الدفع يقلل من رصيد العميل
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
            -v_amount, -- الدفع يقلل من رصيد السائق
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
            -v_amount, -- الدفع يقلل من رصيد المقاول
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
\$\$ LANGUAGE plpgsql;

CREATE TRIGGER trg_apply_payment_balances 
    AFTER INSERT OR DELETE OR UPDATE 
    ON payments 
    FOR EACH ROW 
    EXECUTE FUNCTION trg_apply_payment_balances();
