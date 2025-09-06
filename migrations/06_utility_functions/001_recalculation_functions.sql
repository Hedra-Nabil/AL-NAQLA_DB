-- ============================================
-- الدوال المساعدة لإعادة الحساب والتحقق
-- ============================================

-- دالة إعادة حساب جميع الأرصدة من نقطة معينة
CREATE OR REPLACE FUNCTION recalculate_all_from_trip_batch(
    p_trip_id INTEGER,
    p_limit INTEGER DEFAULT 20
) RETURNS TABLE(updated_count INTEGER, last_trip_id INTEGER) AS \$\$
DECLARE
    v_count INTEGER := 0;
    v_last_trip_id INTEGER := p_trip_id;
    r RECORD;
BEGIN
    -- إعادة حساب الرحلات من النقطة المحددة
    FOR r IN
        SELECT trip_id, customer_id, driver_id, contractor_id, vehicle_number,
               total_cost, driver_fare, contractor_cost, net_trip
        FROM trips
        WHERE trip_id >= p_trip_id
        ORDER BY trip_id ASC
        LIMIT p_limit
    LOOP
        -- إعادة حساب رصيد العميل
        IF r.customer_id IS NOT NULL THEN
            PERFORM log_balance_transaction(
                'customer', 
                r.customer_id::TEXT,
                'recalculation',
                COALESCE(r.total_cost, 0),
                r.customer_id, NULL, NULL, NULL, r.trip_id,
                'Recalculation for trip ' || r.trip_id
            );
        END IF;
        
        -- إعادة حساب رصيد السائق
        IF r.driver_id IS NOT NULL THEN
            PERFORM log_balance_transaction(
                'driver', 
                r.driver_id::TEXT,
                'recalculation',
                COALESCE(r.driver_fare, 0),
                NULL, r.driver_id, NULL, NULL, r.trip_id,
                'Recalculation for trip ' || r.trip_id
            );
        END IF;
        
        -- إعادة حساب رصيد المقاول
        IF r.contractor_id IS NOT NULL THEN
            PERFORM log_balance_transaction(
                'contractor', 
                r.contractor_id::TEXT,
                'recalculation',
                COALESCE(r.contractor_cost, 0),
                NULL, NULL, r.contractor_id, NULL, r.trip_id,
                'Recalculation for trip ' || r.trip_id
            );
        END IF;
        
        -- إعادة حساب رصيد المركبة
        IF r.vehicle_number IS NOT NULL THEN
            PERFORM log_balance_transaction(
                'vehicle', 
                r.vehicle_number,
                'recalculation',
                COALESCE(r.net_trip, 0),
                NULL, NULL, NULL, r.vehicle_number, r.trip_id,
                'Recalculation for trip ' || r.trip_id
            );
        END IF;
        
        v_last_trip_id := r.trip_id;
        v_count := v_count + 1;
    END LOOP;
    
    RETURN QUERY SELECT v_count, v_last_trip_id;
END;
\$\$ LANGUAGE plpgsql;
