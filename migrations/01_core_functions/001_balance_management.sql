-- ============================================
-- الدوال الأساسية لإدارة الأرصدة
-- ============================================

-- 1. دالة تسجيل معاملات الأرصدة (القلب النابض للنظام)
CREATE OR REPLACE FUNCTION log_balance_transaction(
    p_entity_type TEXT,        -- نوع الكيان: customer, driver, contractor, vehicle
    p_entity_id TEXT,          -- معرف الكيان
    p_transaction_type TEXT,   -- نوع المعاملة: trip, payment, maintenance, etc.
    p_amount NUMERIC(14,2),     -- المبلغ (موجب أو سالب)
    p_customer_id INTEGER,     -- معرف العميل (اختياري)
    p_driver_id INTEGER,       -- معرف السائق (اختياري)
    p_contractor_id INTEGER,   -- معرف المقاول (اختياري)
    p_vehicle_number TEXT,     -- رقم المركبة (اختياري)
    p_reference_id INTEGER,    -- معرف المرجع (trip_id, payment_id, etc.)
    p_description TEXT         -- وصف المعاملة
) RETURNS VOID AS \$\$
DECLARE
    v_balance_before NUMERIC(14,2);
    v_balance_after NUMERIC(14,2);
    v_current_balance NUMERIC(14,2);
BEGIN
    -- جلب الرصيد الحالي بناء على نوع الكيان
    CASE p_entity_type
        WHEN 'customer' THEN
            SELECT COALESCE(current_balance, 0) INTO v_current_balance
            FROM customers WHERE customer_id = p_entity_id::INTEGER;
            
        WHEN 'driver' THEN
            SELECT COALESCE(current_balance, 0) INTO v_current_balance
            FROM drivers WHERE driver_id = p_entity_id::INTEGER;
            
        WHEN 'contractor' THEN
            SELECT COALESCE(current_balance, 0) INTO v_current_balance
            FROM contractors WHERE contractor_id = p_entity_id::INTEGER;
            
        WHEN 'vehicle' THEN
            SELECT COALESCE(vehicle_balance, 0) INTO v_current_balance
            FROM vehicles WHERE vehicle_number = p_entity_id;
            
        ELSE
            v_current_balance := 0;
    END CASE;
    
    -- حساب الأرصدة الجديدة
    v_balance_before := v_current_balance;
    v_balance_after := v_current_balance + p_amount;
    
    -- تسجيل الحركة في balance_history
    INSERT INTO balance_history(
        entity_type, entity_id, customer_id, driver_id, contractor_id, vehicle_number,
        transaction_type, reference_id, amount, balance_before, balance_after, description, created_at
    )
    VALUES (
        p_entity_type, p_entity_id, p_customer_id, p_driver_id, p_contractor_id, p_vehicle_number,
        p_transaction_type, p_reference_id, p_amount, v_balance_before, v_balance_after, p_description, NOW()
    );
    
    -- تحديث الرصيد في الجدول الرئيسي
    CASE p_entity_type
        WHEN 'customer' THEN
            UPDATE customers SET current_balance = v_balance_after, updated_at = NOW()
            WHERE customer_id = p_entity_id::INTEGER;
            
        WHEN 'driver' THEN
            UPDATE drivers SET current_balance = v_balance_after, updated_at = NOW()
            WHERE driver_id = p_entity_id::INTEGER;
            
        WHEN 'contractor' THEN
            UPDATE contractors SET current_balance = v_balance_after, updated_at = NOW()
            WHERE contractor_id = p_entity_id::INTEGER;
            
        WHEN 'vehicle' THEN
            UPDATE vehicles SET vehicle_balance = v_balance_after, updated_at = NOW()
            WHERE vehicle_number = p_entity_id;
    END CASE;
    
END;
\$\$ LANGUAGE plpgsql;

-- 2. دالة جلب الإعدادات (مهمة جدا للنظام)
CREATE OR REPLACE FUNCTION fn_get_setting_int(p_key TEXT) RETURNS INTEGER AS \$\$
BEGIN
    RETURN (SELECT NULLIF(trim(value),'')::int FROM app_settings WHERE key = p_key LIMIT 1);
END;
\$\$ LANGUAGE plpgsql;

-- 3. دالة التحقق من صحة الأرصدة
CREATE OR REPLACE FUNCTION verify_and_correct_balances(p_trip_id INTEGER) 
RETURNS TABLE(entity_type TEXT, corrected BOOLEAN, message TEXT) AS \$\$
DECLARE
    r_trip RECORD;
    r_prev RECORD;
    v_expected_balance_before NUMERIC;
    v_expected_balance_after NUMERIC;
    v_expected_addition_before NUMERIC;
    v_expected_addition_after NUMERIC;
BEGIN
    -- جلب بيانات الرحلة
    SELECT * INTO r_trip FROM trips WHERE trip_id = p_trip_id;
    
    IF r_trip.customer_id IS NULL THEN
        RETURN QUERY SELECT 'customer'::TEXT, FALSE, 'No customer associated';
        RETURN;
    END IF;
    
    -- جلب الرحلة السابقة
    SELECT customer_balance_after, balance_addition_after INTO r_prev
    FROM trips 
    WHERE customer_id = r_trip.customer_id 
      AND (trip_date < r_trip.trip_date OR (trip_date = r_trip.trip_date AND trip_id < r_trip.trip_id))
    ORDER BY trip_date DESC, trip_id DESC 
    LIMIT 1;
    
    -- حساب الأرصدة المتوقعة
    IF r_prev IS NOT NULL THEN
        v_expected_balance_before := r_prev.customer_balance_after;
        v_expected_addition_before := r_prev.balance_addition_after;
    ELSE
        SELECT COALESCE(current_balance, 0), 0 
        INTO v_expected_balance_before, v_expected_addition_before
        FROM customers 
        WHERE customer_id = r_trip.customer_id;
    END IF;
    
    v_expected_balance_after := v_expected_balance_before + COALESCE(r_trip.total_cost, 0);
    v_expected_addition_after := v_expected_addition_before + COALESCE(r_trip.balance_addition, 0);
    
    -- التحقق من دقة الأرصدة
    IF r_trip.customer_balance_before IS DISTINCT FROM v_expected_balance_before OR
       r_trip.customer_balance_after IS DISTINCT FROM v_expected_balance_after OR
       r_trip.balance_addition_before IS DISTINCT FROM v_expected_addition_before OR
       r_trip.balance_addition_after IS DISTINCT FROM v_expected_addition_after THEN
        
        -- تصحيح الأرصدة
        UPDATE trips
        SET customer_balance_before = v_expected_balance_before,
            customer_balance_after = v_expected_balance_after,
            balance_addition_before = v_expected_addition_before,
            balance_addition_after = v_expected_addition_after,
            updated_at = NOW()
        WHERE trip_id = p_trip_id;
        
        RETURN QUERY SELECT 'customer'::TEXT, TRUE, 
            'Corrected: balance=' || v_expected_balance_before || '->' || v_expected_balance_after ||
            ', addition=' || v_expected_addition_before || '->' || v_expected_addition_after;
    ELSE
        RETURN QUERY SELECT 'customer'::TEXT, FALSE, 'Balances are correct';
    END IF;
END;
\$\$ LANGUAGE plpgsql;
