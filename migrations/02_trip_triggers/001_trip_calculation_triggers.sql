-- ============================================
-- محفزات الحسابات للرحلات (BEFORE)
-- ============================================

-- محفز حساب التكلفة الإجمالية
CREATE OR REPLACE FUNCTION trg_compute_total_cost() RETURNS TRIGGER AS \$\$
BEGIN
    -- total_cost = unit_price * billing_weight
    NEW.total_cost := COALESCE(NEW.unit_price, 0) * COALESCE(NEW.billing_weight, 0);
    RETURN NEW;
END;
\$\$ LANGUAGE plpgsql;

CREATE TRIGGER trg_compute_total_cost 
    BEFORE INSERT OR UPDATE OF unit_price, billing_weight 
    ON trips 
    FOR EACH ROW 
    EXECUTE FUNCTION trg_compute_total_cost();

-- محفز حساب تكلفة المقاول
CREATE OR REPLACE FUNCTION trg_compute_contractor_cost() RETURNS TRIGGER AS \$\$
BEGIN
    -- contractor_cost = contractor_billing * billing_weight
    NEW.contractor_cost := COALESCE(NEW.contractor_billing, 0) * COALESCE(NEW.billing_weight, 0);
    RETURN NEW;
END;
\$\$ LANGUAGE plpgsql;

CREATE TRIGGER trg_compute_contractor_cost 
    BEFORE INSERT OR UPDATE OF contractor_billing, billing_weight 
    ON trips 
    FOR EACH ROW 
    EXECUTE FUNCTION trg_compute_contractor_cost();

-- محفز حساب صافي الرحلة للمقاولين المملوكين للشركة
CREATE OR REPLACE FUNCTION trg_compute_net_trip() RETURNS TRIGGER AS \$\$
DECLARE 
    v_company_id INTEGER;
BEGIN
    v_company_id := fn_get_setting_int('company');
    
    IF v_company_id IS NOT NULL AND NEW.contractor_id = v_company_id THEN
        -- net_trip = contractor_cost - trip_costs
        NEW.net_trip := COALESCE(NEW.contractor_cost, 0) - COALESCE(NEW.trip_costs, 0);
    ELSE
        NEW.net_trip := NULL;
    END IF;
    
    RETURN NEW;
END;
\$\$ LANGUAGE plpgsql;

CREATE TRIGGER trg_compute_net_trip 
    BEFORE INSERT OR UPDATE OF contractor_id, contractor_cost, trip_costs 
    ON trips 
    FOR EACH ROW 
    EXECUTE FUNCTION trg_compute_net_trip();

-- محفز تحديث تكاليف الرحلة من جدول transport_costs
CREATE OR REPLACE FUNCTION trg_update_trip_costs_from_transport() RETURNS TRIGGER AS \$\$
DECLARE 
    v_total NUMERIC(14,2);
    v_trip_id INTEGER;
BEGIN
    -- تحديد trip_id بناء على نوع العملية
    IF TG_OP = 'DELETE' THEN
        v_trip_id := OLD.trip_id;
    ELSE
        v_trip_id := NEW.trip_id;
    END IF;
    
    -- حساب التكاليف الإجمالية
    v_total := COALESCE(fn_calc_trip_costs(v_trip_id), 0);
    
    -- تحديث تكاليف الرحلة
    UPDATE trips 
    SET trip_costs = v_total, 
        updated_at = NOW()
    WHERE trip_id = v_trip_id;
    
    RETURN NULL;
END;
\$\$ LANGUAGE plpgsql;

CREATE TRIGGER trg_update_trip_costs_from_transport 
    AFTER INSERT OR DELETE OR UPDATE 
    ON transport_costs 
    FOR EACH ROW 
    EXECUTE FUNCTION trg_update_trip_costs_from_transport();
