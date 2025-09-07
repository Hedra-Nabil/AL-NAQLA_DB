-- ============================================
-- محفزات تحديث الأرصدة للصيانة
-- ============================================
DROP TRIGGER IF EXISTS trg_sync_vehicle_balance_on_maintenance ON vehicle_maintenances;

-- 1. محفز تحديث رصيد المركبة عند الصيانة
CREATE OR REPLACE FUNCTION trg_sync_vehicle_balance_on_maintenance() RETURNS TRIGGER AS $$
DECLARE
    v_delta NUMERIC(14,2);
BEGIN
    -- حساب التغيير في تكلفة الصيانة
    IF TG_OP = 'INSERT' THEN
        v_delta := COALESCE(NEW.total_cost, 0);
    ELSIF TG_OP = 'UPDATE' THEN
        v_delta := COALESCE(NEW.total_cost, 0) - COALESCE(OLD.total_cost, 0);
    ELSIF TG_OP = 'DELETE' THEN
        v_delta := COALESCE(OLD.total_cost, 0);
    END IF;
    
    -- إذا لم يكن هناك تغيير أو لا توجد مركبة لا نفعل شيء
    IF v_delta = 0 OR (TG_OP <> 'DELETE' AND NEW.vehicle_number IS NULL) THEN
        RETURN NEW;
    END IF;

    -- تسجيل الحركة في الأرصدة (الصيانة تقلل الرصيد)
    IF TG_OP = 'INSERT' OR TG_OP = 'UPDATE' THEN
        PERFORM log_balance_transaction(
            'vehicle', 
            NEW.vehicle_number,
            'maintenance',
            -v_delta, -- سالب لأن الصيانة تقلل الرصيد
            NULL, -- p_customer_id
            NULL, -- p_driver_id
            NULL, -- p_contractor_id
            NEW.vehicle_number, -- p_vehicle_number
            NEW.id, -- p_reference_id
            'Maintenance cost for vehicle ' || NEW.vehicle_number -- p_description
        );
    ELSIF TG_OP = 'DELETE' THEN
        PERFORM log_balance_transaction(
            'vehicle', 
            OLD.vehicle_number,
            'maintenance_deletion',
            v_delta, -- موجب لأن الحذف يعيد الرصيد
            NULL, -- p_customer_id
            NULL, -- p_driver_id
            NULL, -- p_contractor_id
            OLD.vehicle_number, -- p_vehicle_number
            OLD.id, -- p_reference_id
            'Maintenance deletion for vehicle ' || OLD.vehicle_number -- p_description
        );
        RETURN OLD;
    END IF;

    RETURN NEW;
END;
$$ LANGUAGE plpgsql;

CREATE TRIGGER trg_sync_vehicle_balance_on_maintenance 
    AFTER INSERT OR UPDATE OF total_cost 
    ON vehicle_maintenances 
    FOR EACH ROW 
    EXECUTE FUNCTION trg_sync_vehicle_balance_on_maintenance();