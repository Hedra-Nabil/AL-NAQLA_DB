-- ============================================
-- محفز تحديث رصيد المقاول الإضافي (extra_diff_contractor)
-- ============================================

-- محفز تحديث رصيد المقاول الإضافي
CREATE OR REPLACE FUNCTION trg_sync_extra_diff_contractor() RETURNS TRIGGER AS \$\$
DECLARE 
    v_extra_contractor_id INTEGER;
    v_delta NUMERIC(14,2);
    v_old_diff NUMERIC(14,2);
    v_new_diff NUMERIC(14,2);
BEGIN
    -- جلب معرف المقاول الإضافي من الإعدادات
    v_extra_contractor_id := fn_get_setting_int('extra_diff_contractor_id');
    
    -- إذا لم يوجد مقاول إضافي لا نفعل شيء
    IF v_extra_contractor_id IS NULL THEN 
        RETURN NEW; 
    END IF;
    
    -- حساب الفرق القديم والجديد
    v_old_diff := COALESCE(OLD.total_cost, 0) - COALESCE(OLD.contractor_cost, 0);
    v_new_diff := COALESCE(NEW.total_cost, 0) - COALESCE(NEW.contractor_cost, 0);
    v_delta := v_new_diff - v_old_diff;
    
    -- إذا لم يكن هناك تغيير لا نفعل شيء
    IF v_delta = 0 THEN 
        RETURN NEW; 
    END IF;
    
    -- تسجيل الحركة في الأرصدة
    PERFORM log_balance_transaction(
        'contractor', 
        v_extra_contractor_id::TEXT,
        'extra_diff',
        v_delta,
        NULL, -- p_customer_id
        NULL, -- p_driver_id
        v_extra_contractor_id, -- p_contractor_id
        NULL, -- p_vehicle_number
        NEW.trip_id, -- p_reference_id
        'Extra difference for trip ' || NEW.trip_id -- p_description
    );
    
    RETURN NEW;
END;
\$\$ LANGUAGE plpgsql;

CREATE TRIGGER trg_sync_extra_diff_contractor 
    AFTER INSERT OR UPDATE OF total_cost, contractor_cost 
    ON trips 
    FOR EACH ROW 
    EXECUTE FUNCTION trg_sync_extra_diff_contractor();
