-- ============================================
-- دوال الحسابات الأساسية
-- ============================================

-- 1. دالة حساب تكاليف الرحلة من جدول transport_costs
CREATE OR REPLACE FUNCTION fn_calc_trip_costs(p_trip_id INTEGER) RETURNS NUMERIC(14,2) AS \$\$
DECLARE
    v_total_cost NUMERIC(14,2) := 0;
BEGIN
    SELECT COALESCE(SUM(total_cost), 0) INTO v_total_cost
    FROM transport_costs 
    WHERE trip_id = p_trip_id;
    
    RETURN v_total_cost;
END;
\$\$ LANGUAGE plpgsql;

-- 2. دالة حساب التكلفة الإجمالية
CREATE OR REPLACE FUNCTION fn_calc_total_cost(p_unit_price NUMERIC, p_billing_weight NUMERIC) 
RETURNS NUMERIC(14,2) AS \$\$
BEGIN
    RETURN COALESCE(p_unit_price, 0) * COALESCE(p_billing_weight, 0);
END;
\$\$ LANGUAGE plpgsql;

-- 3. دالة حساب تكلفة المقاول
CREATE OR REPLACE FUNCTION fn_calc_contractor_cost(p_contractor_billing NUMERIC, p_billing_weight NUMERIC) 
RETURNS NUMERIC(14,2) AS \$\$
BEGIN
    RETURN COALESCE(p_contractor_billing, 0) * COALESCE(p_billing_weight, 0);
END;
\$\$ LANGUAGE plpgsql;

-- 4. دالة حساب صافي الرحلة للمقاولين المملوكين للشركة
CREATE OR REPLACE FUNCTION fn_calc_net_trip(
    p_total_cost NUMERIC,
    p_contractor_cost NUMERIC,
    p_driver_fare NUMERIC,
    p_scale_cost NUMERIC
) RETURNS NUMERIC(14,2) AS \$\$
BEGIN
    RETURN COALESCE(p_total_cost, 0) - COALESCE(p_contractor_cost, 0) - COALESCE(p_driver_fare, 0) - COALESCE(p_scale_cost, 0);
END;
\$\$ LANGUAGE plpgsql;

-- 5. دالة حساب إجمالي تكلفة الصيانة
CREATE OR REPLACE FUNCTION fn_calc_maintenance_total(
    p_labor_cost NUMERIC,
    p_parts_cost NUMERIC,
    p_other_cost NUMERIC
) RETURNS NUMERIC(14,2) AS \$\$
BEGIN
    RETURN COALESCE(p_labor_cost, 0) + COALESCE(p_parts_cost, 0) + COALESCE(p_other_cost, 0);
END;
\$\$ LANGUAGE plpgsql;
