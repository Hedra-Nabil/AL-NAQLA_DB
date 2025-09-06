-- ============================================
-- دوال التحقق والتحقق من صحة البيانات
-- ============================================

-- 1. دالة التحقق من وجود المركبة
CREATE OR REPLACE FUNCTION fn_validate_vehicle(p_vehicle_number TEXT, p_is_temporary BOOLEAN DEFAULT FALSE) 
RETURNS BOOLEAN AS \$\$
DECLARE
    v_exists BOOLEAN := FALSE;
BEGIN
    IF p_is_temporary THEN
        RETURN TRUE; -- المركبات المؤقتة مقبولة دائما
    END IF;
    
    SELECT EXISTS(SELECT 1 FROM vehicles WHERE vehicle_number = p_vehicle_number) INTO v_exists;
    RETURN v_exists;
END;
\$\$ LANGUAGE plpgsql;

-- 2. دالة التحقق من صحة بيانات الرحلة
CREATE OR REPLACE FUNCTION fn_validate_trip_data(
    p_customer_id INTEGER,
    p_driver_id INTEGER,
    p_contractor_id INTEGER,
    p_vehicle_number TEXT,
    p_trip_date DATE,
    p_billing_weight NUMERIC
) RETURNS TEXT AS \$\$
DECLARE
    v_error_msg TEXT := '';
BEGIN
    -- التحقق من وجود العميل
    IF p_customer_id IS NULL OR NOT EXISTS(SELECT 1 FROM customers WHERE customer_id = p_customer_id) THEN
        v_error_msg := v_error_msg || 'Invalid customer_id; ';
    END IF;
    
    -- التحقق من وجود السائق
    IF p_driver_id IS NULL OR NOT EXISTS(SELECT 1 FROM drivers WHERE driver_id = p_driver_id) THEN
        v_error_msg := v_error_msg || 'Invalid driver_id; ';
    END IF;
    
    -- التحقق من وجود المقاول
    IF p_contractor_id IS NULL OR NOT EXISTS(SELECT 1 FROM contractors WHERE contractor_id = p_contractor_id) THEN
        v_error_msg := v_error_msg || 'Invalid contractor_id; ';
    END IF;
    
    -- التحقق من وجود المركبة
    IF p_vehicle_number IS NULL OR p_vehicle_number = '' THEN
        v_error_msg := v_error_msg || 'Vehicle number is required; ';
    END IF;
    
    -- التحقق من تاريخ الرحلة
    IF p_trip_date IS NULL THEN
        v_error_msg := v_error_msg || 'Trip date is required; ';
    END IF;
    
    -- التحقق من الوزن
    IF p_billing_weight IS NULL OR p_billing_weight <= 0 THEN
        v_error_msg := v_error_msg || 'Invalid billing weight; ';
    END IF;
    
    RETURN TRIM(v_error_msg);
END;
\$\$ LANGUAGE plpgsql;

-- 3. دالة التحقق من صحة بيانات الدفع
CREATE OR REPLACE FUNCTION fn_validate_payment_data(
    p_customer_id INTEGER,
    p_amount NUMERIC,
    p_payment_date DATE,
    p_payment_method TEXT
) RETURNS TEXT AS \$\$
DECLARE
    v_error_msg TEXT := '';
BEGIN
    -- التحقق من وجود العميل
    IF p_customer_id IS NULL OR NOT EXISTS(SELECT 1 FROM customers WHERE customer_id = p_customer_id) THEN
        v_error_msg := v_error_msg || 'Invalid customer_id; ';
    END IF;
    
    -- التحقق من المبلغ
    IF p_amount IS NULL OR p_amount <= 0 THEN
        v_error_msg := v_error_msg || 'Invalid payment amount; ';
    END IF;
    
    -- التحقق من تاريخ الدفع
    IF p_payment_date IS NULL THEN
        v_error_msg := v_error_msg || 'Payment date is required; ';
    END IF;
    
    -- التحقق من طريقة الدفع
    IF p_payment_method IS NULL OR p_payment_method = '' THEN
        v_error_msg := v_error_msg || 'Payment method is required; ';
    END IF;
    
    RETURN TRIM(v_error_msg);
END;
\$\$ LANGUAGE plpgsql;
