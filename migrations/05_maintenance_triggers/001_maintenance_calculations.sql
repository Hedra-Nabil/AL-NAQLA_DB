-- ============================================
-- محفزات معالجة صيانة المركبات
-- ============================================

-- محفز تحديث رصيد المركبة عند الصيانة
CREATE OR REPLACE FUNCTION trg_sync_vehicle_balance_on_maintenance() RETURNS TRIGGER AS \$\$
DECLARE
    v_delta NUMERIC(14,2);
BEGIN
    v_delta := COALESCE(NEW.total_cost, 0) - COALESCE(OLD.total_cost, 0);
    
    IF v_delta = 0 OR NEW.vehicle_number IS NULL THEN
        RETURN NEW;
    END IF;
    
    -- استخدام الـ function الجديدة لتسجيل الحركة
    PERFORM log_balance_transaction(
        'vehicle', 
        NEW.vehicle_number,
        'maintenance',
        -v_delta, -- الصيانة تقلل من رصيد المركبة
        NULL, -- p_customer_id
        NULL, -- p_driver_id
        NULL, -- p_contractor_id
        NEW.vehicle_number, -- p_vehicle_number
        NEW.id, -- p_reference_id
        'Maintenance cost for vehicle ' || NEW.vehicle_number -- p_description
    );
    
    RETURN NEW;
END;
\$\$ LANGUAGE plpgsql;

CREATE TRIGGER trg_sync_vehicle_balance_on_maintenance 
    AFTER INSERT OR UPDATE OF total_cost 
    ON vehicle_maintenances 
    FOR EACH ROW 
    EXECUTE FUNCTION trg_sync_vehicle_balance_on_maintenance();
