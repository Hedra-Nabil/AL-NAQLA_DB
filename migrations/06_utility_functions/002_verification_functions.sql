-- ============================================
-- دوال التحقق والتصحيح
-- ============================================

-- 1. دالة التحقق من صحة جميع الأرصدة
CREATE OR REPLACE FUNCTION verify_all_balances() 
RETURNS TABLE(entity_type TEXT, entity_id TEXT, is_correct BOOLEAN, message TEXT) AS run_migration.py
DECLARE
    r RECORD;
BEGIN
    -- التحقق من أرصدة العملاء
    FOR r IN 
        SELECT customer_id, customer_name, current_balance
        FROM customers
        WHERE current_balance IS NOT NULL
    LOOP
        -- حساب الرصيد المتوقع من balance_history
        DECLARE
            v_expected_balance NUMERIC;
        BEGIN
            SELECT COALESCE(SUM(amount), 0) INTO v_expected_balance
            FROM balance_history
            WHERE entity_type = 'customer' AND entity_id = r.customer_id::TEXT;
            
            IF r.current_balance IS DISTINCT FROM v_expected_balance THEN
                RETURN QUERY SELECT 'customer'::TEXT, r.customer_id::TEXT, FALSE, 
                    'Expected: ' || v_expected_balance || ', Actual: ' || r.current_balance;
            ELSE
                RETURN QUERY SELECT 'customer'::TEXT, r.customer_id::TEXT, TRUE, 'Balance is correct';
            END IF;
        END;
    END LOOP;
    
    -- التحقق من أرصدة السائقين
    FOR r IN 
        SELECT driver_id, driver_name, current_balance
        FROM drivers
        WHERE current_balance IS NOT NULL
    LOOP
        DECLARE
            v_expected_balance NUMERIC;
        BEGIN
            SELECT COALESCE(SUM(amount), 0) INTO v_expected_balance
            FROM balance_history
            WHERE entity_type = 'driver' AND entity_id = r.driver_id::TEXT;
            
            IF r.current_balance IS DISTINCT FROM v_expected_balance THEN
                RETURN QUERY SELECT 'driver'::TEXT, r.driver_id::TEXT, FALSE, 
                    'Expected: ' || v_expected_balance || ', Actual: ' || r.current_balance;
            ELSE
                RETURN QUERY SELECT 'driver'::TEXT, r.driver_id::TEXT, TRUE, 'Balance is correct';
            END IF;
        END;
    END LOOP;
    
    -- التحقق من أرصدة المقاولين
    FOR r IN 
        SELECT contractor_id, contractor_name, current_balance
        FROM contractors
        WHERE current_balance IS NOT NULL
    LOOP
        DECLARE
            v_expected_balance NUMERIC;
        BEGIN
            SELECT COALESCE(SUM(amount), 0) INTO v_expected_balance
            FROM balance_history
            WHERE entity_type = 'contractor' AND entity_id = r.contractor_id::TEXT;
            
            IF r.current_balance IS DISTINCT FROM v_expected_balance THEN
                RETURN QUERY SELECT 'contractor'::TEXT, r.contractor_id::TEXT, FALSE, 
                    'Expected: ' || v_expected_balance || ', Actual: ' || r.current_balance;
            ELSE
                RETURN QUERY SELECT 'contractor'::TEXT, r.contractor_id::TEXT, TRUE, 'Balance is correct';
            END IF;
        END;
    END LOOP;
    
    -- التحقق من أرصدة المركبات
    FOR r IN 
        SELECT vehicle_number, vehicle_balance
        FROM vehicles
        WHERE vehicle_balance IS NOT NULL
    LOOP
        DECLARE
            v_expected_balance NUMERIC;
        BEGIN
            SELECT COALESCE(SUM(amount), 0) INTO v_expected_balance
            FROM balance_history
            WHERE entity_type = 'vehicle' AND entity_id = r.vehicle_number;
            
            IF r.vehicle_balance IS DISTINCT FROM v_expected_balance THEN
                RETURN QUERY SELECT 'vehicle'::TEXT, r.vehicle_number, FALSE, 
                    'Expected: ' || v_expected_balance || ', Actual: ' || r.vehicle_balance;
            ELSE
                RETURN QUERY SELECT 'vehicle'::TEXT, r.vehicle_number, TRUE, 'Balance is correct';
            END IF;
        END;
    END LOOP;
    
END;
run_migration.py LANGUAGE plpgsql;

-- 2. دالة إعادة حساب جميع الأرصدة من نقطة معينة
CREATE OR REPLACE FUNCTION recalculate_all_from_trip_batch(
    p_trip_id INTEGER,
    p_limit INTEGER DEFAULT 20
) RETURNS TABLE(updated_count INTEGER, last_trip_id INTEGER) AS run_migration.py
DECLARE
    r_trip RECORD;
    v_customer_count INTEGER := 0;
    v_driver_count INTEGER := 0;
    v_contractor_count INTEGER := 0;
    v_vehicle_count INTEGER := 0;
    v_last_trip_id INTEGER := p_trip_id;
BEGIN
    -- جلب بيانات الرحلة
    SELECT * INTO r_trip FROM trips WHERE trip_id = p_trip_id;
    
    IF r_trip IS NULL THEN
        RETURN QUERY SELECT 0, p_trip_id;
        RETURN;
    END IF;
    
    -- إعادة حساب رحلات العميل
    IF r_trip.customer_id IS NOT NULL THEN
        SELECT recalc_customer_trips_batch(
            r_trip.customer_id, 
            r_trip.trip_date, 
            p_trip_id, 
            p_limit
        ) INTO v_customer_count;
    END IF;
    
    -- إعادة حساب رحلات السائق
    IF r_trip.driver_id IS NOT NULL THEN
        SELECT recalc_driver_trips_batch(
            r_trip.driver_id, 
            r_trip.trip_date, 
            p_trip_id, 
            p_limit
        ) INTO v_driver_count;
    END IF;
    
    -- إعادة حساب رحلات المقاول
    IF r_trip.contractor_id IS NOT NULL THEN
        SELECT recalc_contractor_trips_batch(
            r_trip.contractor_id, 
            r_trip.trip_date, 
            p_trip_id, 
            p_limit
        ) INTO v_contractor_count;
    END IF;
    
    -- إعادة حساب رحلات المركبة
    IF r_trip.vehicle_number IS NOT NULL THEN
        SELECT recalc_vehicle_trips_batch(
            r_trip.vehicle_number, 
            r_trip.trip_date, 
            p_trip_id, 
            p_limit
        ) INTO v_vehicle_count;
    END IF;
    
    -- حساب آخر trip_id تم تحديثه
    SELECT MAX(trip_id) INTO v_last_trip_id
    FROM trips
    WHERE trip_date >= r_trip.trip_date
      AND trip_id >= p_trip_id;
    
    RETURN QUERY SELECT 
        v_customer_count + v_driver_count + v_contractor_count + v_vehicle_count,
        COALESCE(v_last_trip_id, p_trip_id);
END;
run_migration.py LANGUAGE plpgsql;