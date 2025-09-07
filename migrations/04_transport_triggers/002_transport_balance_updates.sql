-- ============================================
-- محفزات تحديث الأرصدة لتكاليف النقل
-- ============================================

-- حذف التريجر إذا كان موجودًا
DROP TRIGGER IF EXISTS trg_handle_scale_cost ON transport_costs;
DROP FUNCTION IF EXISTS trg_handle_scale_cost();

-- 1. محفز التعامل مع تكلفة الميزان
CREATE OR REPLACE FUNCTION trg_handle_scale_cost() RETURNS TRIGGER AS $$
DECLARE
    v_trip_id INTEGER;
    v_customer_id INTEGER;
    v_old_cost NUMERIC := COALESCE(OLD.scale_cost, 0);
    v_new_cost NUMERIC := COALESCE(NEW.scale_cost, 0);
    v_old_bool BOOLEAN := COALESCE(OLD.scale_bool, false);
    v_new_bool BOOLEAN := COALESCE(NEW.scale_bool, false);
    v_delta NUMERIC := 0;
BEGIN
    v_trip_id := COALESCE(NEW.trip_id, OLD.trip_id);
    
    -- جلب customer_id من الرحلة
    SELECT customer_id INTO v_customer_id 
    FROM trips 
    WHERE trip_id = v_trip_id;
    
    -- حساب التغيير في تكلفة الميزان
    IF v_new_bool AND NOT v_old_bool THEN
        v_delta := v_new_cost;
    ELSIF NOT v_new_bool AND v_old_bool THEN
        v_delta := -v_old_cost;
    ELSIF v_new_bool AND v_old_bool THEN
        v_delta := v_new_cost - v_old_cost;
    END IF;
    
    -- تطبيق التغيير على رصيد العميل
    IF v_customer_id IS NOT NULL AND v_delta <> 0 THEN
        -- تسجيل الحركة في الأرصدة
        PERFORM log_balance_transaction(
            'customer', 
            v_customer_id::TEXT,
            'scale',
            v_delta,
            v_customer_id, -- p_customer_id
            NULL, -- p_driver_id
            NULL, -- p_contractor_id
            NULL, -- p_vehicle_number
            v_trip_id, -- p_reference_id
            'Scale cost posted for trip ' || v_trip_id -- p_description
        );
        
        -- إضافة note للرحلة
        UPDATE trips 
        SET notes = COALESCE(notes, '') || E'\nالشريحة بقيمة ' || v_new_cost || ' على العميل',
            updated_at = NOW()
        WHERE trip_id = v_trip_id;
    END IF;
    
    -- تطبيق التغيير على رصيد المقاول
    IF v_customer_id IS NOT NULL AND v_delta <> 0 THEN
        -- تسجيل الحركة في الأرصدة للمقاول
        PERFORM log_balance_transaction(
            'contractor', 
            (SELECT contractor_id FROM trips WHERE trip_id = v_trip_id)::TEXT,
            'scale_contractor',
            -v_delta, -- القيمة سالبة لأن المقاول يستلم المبلغ
            NULL, -- p_customer_id
            NULL, -- p_driver_id
            (SELECT contractor_id FROM trips WHERE trip_id = v_trip_id), -- p_contractor_id
            NULL, -- p_vehicle_number
            v_trip_id, -- p_reference_id
            'Scale cost transferred to contractor for trip ' || v_trip_id -- p_description
        );
    END IF;

    -- تحديث الأرصدة النهائية بعد إعادة الحساب
    PERFORM recalculate_final_balances(v_trip_id);
    
    RETURN NEW;
END;
$$ LANGUAGE plpgsql;

CREATE TRIGGER trg_handle_scale_cost 
    AFTER INSERT OR UPDATE OF scale_cost, scale_bool 
    ON transport_costs 
    FOR EACH ROW 
    EXECUTE FUNCTION trg_handle_scale_cost();