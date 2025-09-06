-- ============================================
-- محفزات تحديث الأرصدة للرحلات (AFTER)
-- ============================================

-- 1. محفز تحديث رصيد العميل
CREATE OR REPLACE FUNCTION trg_sync_customer_balance() RETURNS TRIGGER AS \$\$
DECLARE 
    v_delta NUMERIC(14,2);
BEGIN
    -- حساب التغيير في التكلفة الإجمالية
    IF TG_OP = 'INSERT' THEN
        v_delta := COALESCE(NEW.total_cost, 0);
    ELSE
        v_delta := COALESCE(NEW.total_cost, 0) - COALESCE(OLD.total_cost, 0);
    END IF;
    
    -- إذا لم يكن هناك تغيير أو لا يوجد عميل لا نفعل شيء
    IF v_delta = 0 OR NEW.customer_id IS NULL THEN 
        RETURN NEW; 
    END IF;
    
    -- تسجيل الحركة في الأرصدة
    PERFORM log_balance_transaction(
        'customer', 
        NEW.customer_id::TEXT,
        'trip',
        v_delta,
        NEW.customer_id, -- p_customer_id
        NULL, -- p_driver_id
        NULL, -- p_contractor_id
        NULL, -- p_vehicle_number
        NEW.trip_id, -- p_reference_id
        'Trip total posted for trip ' || NEW.trip_id -- p_description
    );
    
    RETURN NEW;
END;
\$\$ LANGUAGE plpgsql;

CREATE TRIGGER trg_sync_customer_balance 
    AFTER INSERT OR UPDATE OF total_cost 
    ON trips 
    FOR EACH ROW 
    EXECUTE FUNCTION trg_sync_customer_balance();

-- 2. محفز تحديث رصيد السائق
CREATE OR REPLACE FUNCTION trg_sync_driver_balance() RETURNS TRIGGER AS \$\$
DECLARE 
    v_delta NUMERIC(14,2);
BEGIN
    -- حساب التغيير في أجرة السائق
    IF TG_OP = 'INSERT' THEN
        v_delta := COALESCE(NEW.driver_fare, 0);
    ELSE
        v_delta := COALESCE(NEW.driver_fare, 0) - COALESCE(OLD.driver_fare, 0);
    END IF;
    
    -- إذا لم يكن هناك تغيير أو لا يوجد سائق لا نفعل شيء
    IF v_delta = 0 OR NEW.driver_id IS NULL THEN 
        RETURN NEW; 
    END IF;
    
    -- تسجيل الحركة في الأرصدة
    PERFORM log_balance_transaction(
        'driver', 
        NEW.driver_id::TEXT,
        'driver_fare',
        v_delta,
        NULL, -- p_customer_id
        NEW.driver_id, -- p_driver_id
        NULL, -- p_contractor_id
        NULL, -- p_vehicle_number
        NEW.trip_id, -- p_reference_id
        'Driver fare for trip ' || NEW.trip_id -- p_description
    );
    
    RETURN NEW;
END;
\$\$ LANGUAGE plpgsql;

CREATE TRIGGER trg_sync_driver_balance 
    AFTER INSERT OR UPDATE OF driver_fare 
    ON trips 
    FOR EACH ROW 
    EXECUTE FUNCTION trg_sync_driver_balance();

-- 3. محفز تحديث رصيد المقاول
CREATE OR REPLACE FUNCTION trg_sync_contractor_balance() RETURNS TRIGGER AS \$\$
DECLARE 
    v_delta NUMERIC(14,2);
BEGIN
    -- حساب التغيير في تكلفة المقاول
    IF TG_OP = 'INSERT' THEN
        v_delta := COALESCE(NEW.contractor_cost, 0);
    ELSE
        v_delta := COALESCE(NEW.contractor_cost, 0) - COALESCE(OLD.contractor_cost, 0);
    END IF;
    
    -- إذا لم يكن هناك تغيير أو لا يوجد مقاول لا نفعل شيء
    IF v_delta = 0 OR NEW.contractor_id IS NULL THEN 
        RETURN NEW; 
    END IF;
    
    -- تسجيل الحركة في الأرصدة
    PERFORM log_balance_transaction(
        'contractor', 
        NEW.contractor_id::TEXT,
        'contractor_cost',
        v_delta,
        NULL, -- p_customer_id
        NULL, -- p_driver_id
        NEW.contractor_id, -- p_contractor_id
        NULL, -- p_vehicle_number
        NEW.trip_id, -- p_reference_id
        'Contractor cost for trip ' || NEW.trip_id -- p_description
    );
    
    RETURN NEW;
END;
\$\$ LANGUAGE plpgsql;

CREATE TRIGGER trg_sync_contractor_balance 
    AFTER INSERT OR UPDATE OF contractor_cost 
    ON trips 
    FOR EACH ROW 
    EXECUTE FUNCTION trg_sync_contractor_balance();

-- 4. محفز تحديث رصيد المركبة
CREATE OR REPLACE FUNCTION trg_sync_vehicle_balance() RETURNS TRIGGER AS \$\$
DECLARE 
    v_delta NUMERIC(14,2);
BEGIN
    -- حساب التغيير في صافي الرحلة
    IF TG_OP = 'INSERT' THEN
        v_delta := COALESCE(NEW.net_trip, 0);
    ELSE
        v_delta := COALESCE(NEW.net_trip, 0) - COALESCE(OLD.net_trip, 0);
    END IF;
    
    -- إذا لم يكن هناك تغيير أو لا توجد مركبة أو مركبة مؤقتة لا نفعل شيء
    IF v_delta = 0 OR NEW.vehicle_number IS NULL OR COALESCE(NEW.is_temporary_vehicle, false) THEN 
        RETURN NEW; 
    END IF;
    
    -- تسجيل الحركة في الأرصدة
    PERFORM log_balance_transaction(
        'vehicle', 
        NEW.vehicle_number,
        'net_trip',
        v_delta,
        NULL, -- p_customer_id
        NULL, -- p_driver_id
        NULL, -- p_contractor_id
        NEW.vehicle_number, -- p_vehicle_number
        NEW.trip_id, -- p_reference_id
        'Net trip for vehicle ' || NEW.vehicle_number -- p_description
    );
    
    RETURN NEW;
END;
\$\$ LANGUAGE plpgsql;

CREATE TRIGGER trg_sync_vehicle_balance 
    AFTER INSERT OR UPDATE OF net_trip 
    ON trips 
    FOR EACH ROW 
    EXECUTE FUNCTION trg_sync_vehicle_balance();
