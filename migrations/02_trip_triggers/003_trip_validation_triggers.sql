-- ============================================
-- محفزات التحقق من صحة البيانات
-- ============================================

-- محفز التحقق من وجود المركبة
CREATE OR REPLACE FUNCTION trg_validate_vehicle() RETURNS TRIGGER AS \$\$
DECLARE 
    v_exists BOOLEAN;
BEGIN
    IF NEW.vehicle_number IS NULL THEN 
        RETURN NEW; 
    END IF;
    
    IF COALESCE(NEW.is_temporary_vehicle, false) = false THEN
        SELECT EXISTS(SELECT 1 FROM vehicles WHERE vehicle_number = NEW.vehicle_number) 
        INTO v_exists;
        
        IF NOT v_exists THEN
            RAISE EXCEPTION 'المركبة رقم % غير مسجلة. سجلها أولا أو اجعل is_temporary_vehicle = TRUE', NEW.vehicle_number;
        END IF;
    END IF;
    
    RETURN NEW;
END;
\$\$ LANGUAGE plpgsql;

CREATE TRIGGER trg_validate_vehicle 
    BEFORE INSERT OR UPDATE OF vehicle_number, is_temporary_vehicle 
    ON trips 
    FOR EACH ROW 
    EXECUTE FUNCTION trg_validate_vehicle();

-- محفز التحقق من صحة بيانات الرحلة
CREATE OR REPLACE FUNCTION trg_validate_trip_data() RETURNS TRIGGER AS \$\$
DECLARE
    v_error_msg TEXT := '';
BEGIN
    -- التحقق من وجود العميل
    IF NEW.customer_id IS NULL OR NOT EXISTS(SELECT 1 FROM customers WHERE customer_id = NEW.customer_id) THEN
        v_error_msg := v_error_msg || 'Invalid customer_id; ';
    END IF;
    
    -- التحقق من وجود السائق
    IF NEW.driver_id IS NULL OR NOT EXISTS(SELECT 1 FROM drivers WHERE driver_id = NEW.driver_id) THEN
        v_error_msg := v_error_msg || 'Invalid driver_id; ';
    END IF;
    
    -- التحقق من وجود المقاول
    IF NEW.contractor_id IS NULL OR NOT EXISTS(SELECT 1 FROM contractors WHERE contractor_id = NEW.contractor_id) THEN
        v_error_msg := v_error_msg || 'Invalid contractor_id; ';
    END IF;
    
    -- التحقق من وجود المركبة
    IF NEW.vehicle_number IS NULL OR NEW.vehicle_number = '' THEN
        v_error_msg := v_error_msg || 'Vehicle number is required; ';
    END IF;
    
    -- التحقق من تاريخ الرحلة
    IF NEW.trip_date IS NULL THEN
        v_error_msg := v_error_msg || 'Trip date is required; ';
    END IF;
    
    -- التحقق من الوزن
    IF NEW.billing_weight IS NULL OR NEW.billing_weight <= 0 THEN
        v_error_msg := v_error_msg || 'Invalid billing weight; ';
    END IF;
    
    -- إذا كان هناك أخطاء إيقاف العملية
    IF TRIM(v_error_msg) != '' THEN
        RAISE EXCEPTION 'Trip validation failed: %', TRIM(v_error_msg);
    END IF;
    
    RETURN NEW;
END;
\$\$ LANGUAGE plpgsql;

CREATE TRIGGER trg_validate_trip_data 
    BEFORE INSERT OR UPDATE 
    ON trips 
    FOR EACH ROW 
    EXECUTE FUNCTION trg_validate_trip_data();
