
-- Table: app_settings
CREATE TABLE app_settings (
    key text,
    value text,
    updated_at timestamp with time zone,

-- Table: balance_history
CREATE TABLE balance_history (
    balance_id integer,
    customer_id integer,
    transaction_type character varying,
    reference_id integer,
    amount numeric,
    balance_before numeric,
    balance_after numeric,
    description text,
    created_at timestamp with time zone,
    driver_id integer,
    contractor_id integer,
    vehicle_number text,
    entity_type text,
    entity_id text,

-- Table: company_ledger
CREATE TABLE company_ledger (
    id bigint,
    trip_id integer,
    entry_type text,
    amount numeric,
    note text,
    created_at timestamp with time zone,

-- Table: contractors
CREATE TABLE contractors (
    contractor_id integer,
    contractor_name character varying,
    contact_phone character varying,
    contact_email character varying,
    service_type character varying,
    current_balance numeric,
    contract_start_date date,
    contract_end_date date,
    status character varying,
    notes text,
    created_at timestamp with time zone,
    updated_at timestamp with time zone,
    last_settlement_date date,
    total_due_since_last_settlement numeric,
    total_paid_since_last_settlement numeric,

-- Table: customers
CREATE TABLE customers (
    customer_id integer,
    customer_name character varying,
    contact_phone character varying,
    contact_email character varying,
    address text,
    current_balance numeric,
    account_created_date timestamp with time zone,
    status character varying,
    notes text,
    created_at timestamp with time zone,
    updated_at timestamp with time zone,
    last_settlement_date date,
    total_due_since_last_settlement numeric,
    total_paid_since_last_settlement numeric,

-- Table: drivers
CREATE TABLE drivers (
    driver_id integer,
    driver_name character varying,
    license_number character varying,
    contact_phone character varying,
    contact_email character varying,
    hire_date date,
    driver_status character varying,
    notes text,
    created_at timestamp with time zone,
    updated_at timestamp with time zone,
    license_type character varying,
    license_expiry date,
    national_id character varying,
    address text,
    current_balance numeric,
    last_settlement_date date,
    total_due_since_last_settlement numeric,
    total_received_since_last_settlement numeric,

-- Table: locations
CREATE TABLE locations (
    location_id integer,
    location_name character varying,
    location_type character varying,
    administrative_region character varying,
    coordinates_lat numeric,
    coordinates_lng numeric,
    is_active boolean,
    created_at timestamp with time zone,
    updated_at timestamp with time zone,

-- Table: payments
CREATE TABLE payments (
    payment_id integer,
    customer_id integer,
    trip_id integer,
    payment_amount numeric,
    payment_type character varying,
    payment_date date,
    payment_method text,
    description text,
    created_at timestamp with time zone,
    updated_at timestamp with time zone,
    driver_id integer,
    contractor_id integer,
    customer_balance_before numeric,
    customer_balance_after numeric,
    contractor_balance_before numeric,
    contractor_balance_after numeric,
    driver_balance_before numeric,
    driver_balance_after numeric,

-- Table: pricing_tables
CREATE TABLE pricing_tables (
    price_id integer,
    origin_region character varying,
    destination_region character varying,
    price_per_ton numeric,
    minimum_weight numeric,
    minimum_charge numeric,
    effective_date date,
    expiry_date date,
    is_active boolean,
    created_at timestamp with time zone,
    updated_at timestamp with time zone,

-- Table: recalc_jobs
CREATE TABLE recalc_jobs (
    job_id bigint,
    trip_id_start integer,
    last_processed_trip_id integer,
    status text,
    created_at timestamp with time zone,
    updated_at timestamp with time zone,

-- Table: transport_costs
CREATE TABLE transport_costs (
    id integer,
    trip_id integer,
    customer_id integer,
    vehicle_number character varying,
    trip_date date,
    advance numeric,
    fuel_cost numeric,
    tolls numeric,
    driver_cost numeric,
    assistant_cost numeric,
    loading_cost numeric,
    tire_cost numeric,
    office_cost numeric,
    maintenance_cost numeric,
    general_expenses numeric,
    scale_cost numeric,
    tax numeric,
    created_at timestamp with time zone,
    updated_at timestamp with time zone,
    scale_bool boolean,

-- Table: trips
CREATE TABLE trips (
    trip_id integer,
    customer_id integer,
    vehicle_number character varying,
    driver_id integer,
    contractor_id integer,
    trip_date date,
    actual_weight numeric,
    billing_weight numeric,
    unit_price numeric,
    total_cost numeric,
    trip_status character varying,
    advance_payment numeric,
    notes text,
    created_at timestamp with time zone,
    updated_at timestamp with time zone,
    net_trip numeric,
    driver_fare numeric,
    contractor_cost numeric,
    origin_location_name text,
    destination_location_name text,
    trip_costs numeric,
    is_temporary_vehicle boolean,
    contractor_billing numeric,
    customer_balance_before numeric,
    customer_balance_after numeric,
    driver_balance_before numeric,
    driver_balance_after numeric,
    contractor_balance_before numeric,
    contractor_balance_after numeric,
    vehicle_balance_before numeric,
    vehicle_balance_after numeric,
    balance_addition numeric,
    balance_addition_before numeric,
    balance_addition_after numeric,

-- Table: v_all_statements
CREATE TABLE v_all_statements (
    entity_type text,
    row_source text,
    row_id bigint,
    payment_id integer,
    payment_type text,
    trip_id integer,
    origin_location_name text,
    destination_location_name text,
    driver_id integer,
    driver_name character varying,
    vehicle_number character varying,
    actual_weight numeric,
    billing_weight numeric,
    balance_before numeric,
    balance_after numeric,
    event_date date,
    created_at timestamp with time zone,
    note text,

-- Table: v_contractor_statement
CREATE TABLE v_contractor_statement (
    row_source text,
    row_id integer,
    payment_id integer,
    payment_type text,
    trip_id integer,
    contractor_id integer,
    contractor_name character varying,
    origin_location_name text,
    destination_location_name text,
    driver_id integer,
    driver_name character varying,
    vehicle_number character varying,
    actual_weight numeric,
    billing_weight numeric,
    advance_payment numeric,
    contractor_cost numeric,
    balance_before numeric,
    balance_after numeric,
    event_date date,
    created_at timestamp with time zone,
    note text,

-- Table: v_customer_statement
CREATE TABLE v_customer_statement (
    row_source text,
    row_id integer,
    payment_id integer,
    payment_type text,
    trip_id integer,
    customer_id integer,
    customer_name character varying,
    origin_location_name text,
    destination_location_name text,
    driver_id integer,
    driver_name character varying,
    vehicle_number character varying,
    actual_weight numeric,
    billing_weight numeric,
    unit_price numeric,
    scale_cost_on_customer numeric,
    advance_payment numeric,
    total_cost numeric,
    balance_before numeric,
    balance_after numeric,
    event_date date,
    created_at timestamp with time zone,
    note text,

-- Table: v_driver_statement
CREATE TABLE v_driver_statement (
    row_source text,
    row_id integer,
    payment_id integer,
    payment_type text,
    trip_id integer,
    driver_id integer,
    driver_name character varying,
    origin_location_name text,
    destination_location_name text,
    customer_id integer,
    customer_name character varying,
    vehicle_number character varying,
    actual_weight numeric,
    billing_weight numeric,
    advance_payment numeric,
    driver_fare numeric,
    balance_before numeric,
    balance_after numeric,
    event_date date,
    created_at timestamp with time zone,
    note text,

-- Table: v_vehicle_statement
CREATE TABLE v_vehicle_statement (
    row_source text,
    row_id bigint,
    payment_id integer,
    payment_type text,
    trip_id integer,
    customer_id integer,
    customer_name character varying,
    origin_location_name text,
    destination_location_name text,
    driver_id integer,
    driver_name character varying,
    vehicle_number character varying,
    actual_weight numeric,
    billing_weight numeric,
    total_cost numeric,
    balance_before numeric,
    balance_after numeric,
    event_date date,
    created_at timestamp with time zone,
    note text,

-- Table: vehicle_balance_history
CREATE TABLE vehicle_balance_history (
    id bigint,
    vehicle_number text,
    reference_type text,
    reference_id integer,
    amount numeric,
    balance_before numeric,
    balance_after numeric,
    note text,
    created_at timestamp with time zone,

-- Table: vehicle_maintenances
CREATE TABLE vehicle_maintenances (
    id integer,
    vehicle_number character varying,
    maintenance_date date,
    oil_and_service_cost numeric,
    tire_cost numeric,
    other_expenses numeric,
    total_cost numeric,
    notes text,
    created_at timestamp with time zone,
    maintenance_type character varying,
    updated_at timestamp with time zone,
    vehicle_balance_before numeric,
    vehicle_balance_after numeric,

-- Table: vehicle_profit_distributions
CREATE TABLE vehicle_profit_distributions (
    id integer,
    vehicle_number character varying,
    distribution_amount numeric,
    distribution_date date,
    notes text,
    created_at timestamp with time zone,
    person_name character varying,
    share_percentage numeric,

-- Table: vehicle_shareholders
CREATE TABLE vehicle_shareholders (
    id integer,
    vehicle_number character varying,
    person_name character varying,
    share_percentage numeric,
    person_balance numeric,
    created_at timestamp with time zone,
    updated_at timestamp with time zone,

-- Table: vehicles
CREATE TABLE vehicles (
    vehicle_number character varying,
    vehicle_type character varying,
    max_capacity numeric,
    vehicle_status character varying,
    last_maintenance_date date,
    registration_date date,
    insurance_expiry date,
    notes text,
    created_at timestamp with time zone,
    updated_at timestamp with time zone,
    vehicle_balance numeric,
    manufacturer character varying,
    model character varying,
    manufacture_year integer,
    engine_capacity numeric,
    fuel_type character varying,
    chassis_number character varying,
    license_renewal_date date,
    gps_username character varying,
    gps_password character varying,
    gps_imei text,

-- Function: trg_sync_driver_cost_from_trip

BEGIN
    IF COALESCE(NEW.driver_fare, 0) IS DISTINCT FROM COALESCE(OLD.driver_fare, 0) THEN
        UPDATE public.transport_costs 
        SET driver_cost = COALESCE(NEW.driver_fare, 0), 
            updated_at = NOW()
        WHERE trip_id = NEW.trip_id 
          AND COALESCE(driver_cost, 0) IS DISTINCT FROM COALESCE(NEW.driver_fare, 0);
    END IF;
    RETURN NEW;
END;


-- Function: trg_sync_driver_fare_from_cost

BEGIN
    IF COALESCE(NEW.driver_cost, 0) IS DISTINCT FROM COALESCE(OLD.driver_cost, 0) THEN
        UPDATE public.trips 
        SET driver_fare = COALESCE(NEW.driver_cost, 0), 
            updated_at = NOW()
        WHERE trip_id = NEW.trip_id 
          AND COALESCE(driver_fare, 0) IS DISTINCT FROM COALESCE(NEW.driver_cost, 0);
    END IF;
    RETURN NEW;
END;


-- Function: trg_compute_net_trip_company_only

DECLARE 
    v_company_id INT;
BEGIN
    v_company_id := public.fn_get_setting_int('company');
    
    IF v_company_id IS NOT NULL AND NEW.contractor_id = v_company_id THEN
        -- net_trip = contractor_cost - trip_costs
        NEW.net_trip := COALESCE(NEW.contractor_cost, 0) - COALESCE(NEW.trip_costs, 0);
    ELSE
        NEW.net_trip := NULL;
    END IF;
    
    RETURN NEW;
END;


-- Function: trg_sync_contractor_extra_diff

DECLARE 
    v_target_id INT; 
    v_old NUMERIC(14,2); 
    v_new NUMERIC(14,2); 
    v_delta NUMERIC(14,2);
BEGIN
    v_target_id := public.fn_get_setting_int('extra_diff_contractor_id');
    
    IF v_target_id IS NULL THEN 
        RETURN NEW; 
    END IF;
    
    v_old := COALESCE(OLD.total_cost, 0) - COALESCE(OLD.contractor_cost, 0);
    v_new := COALESCE(NEW.total_cost, 0) - COALESCE(NEW.contractor_cost, 0);
    v_delta := v_new - v_old;
    
    IF v_delta <> 0 THEN
        UPDATE public.contractors 
        SET current_balance = COALESCE(current_balance, 0) + v_delta, 
            updated_at = NOW()
        WHERE contractor_id = v_target_id;
    END IF;
    
    RETURN NEW;
END;


-- Function: trg_sync_customer_balance_on_total

DECLARE 
    v_delta NUMERIC(14,2); 
    v_old NUMERIC(14,2); 
    v_new NUMERIC(14,2); 
    v_before NUMERIC(14,2);
BEGIN
    v_old := COALESCE(OLD.total_cost, 0); 
    v_new := COALESCE(NEW.total_cost, 0); 
    v_delta := v_new - v_old;
    
    IF v_delta = 0 OR NEW.customer_id IS NULL THEN 
        RETURN NEW; 
    END IF;
    
    SELECT current_balance INTO v_before 
    FROM public.customers 
    WHERE customer_id = NEW.customer_id;
    
    UPDATE public.customers 
    SET current_balance = COALESCE(current_balance, 0) + v_delta, 
        updated_at = NOW() 
    WHERE customer_id = NEW.customer_id;
    
    INSERT INTO public.balance_history(
        customer_id, transaction_type, reference_id, 
        amount, balance_before, balance_after, 
        description, created_at
    )
    VALUES (
        NEW.customer_id, 'trip', NEW.trip_id, 
        v_delta, v_before, v_before + v_delta, 
        'Trip total posted', NOW()
    );
    
    RETURN NEW;
END;


-- Function: update_subsequent_trips_manual

DECLARE
    r RECORD;
    v_updated_count INT := 0;
    v_prev_balance NUMERIC;
BEGIN
    -- تحديث رحلات العميل اللاحقة
    IF p_customer_id IS NOT NULL THEN
        FOR r IN SELECT trip_id, total_cost, trip_date
                 FROM public.trips
                 WHERE customer_id = p_customer_id
                   AND (p_from_date IS NULL OR trip_date >= p_from_date)
                 ORDER BY trip_date ASC, trip_id ASC
        LOOP
            -- جلب الرصيد من الرحلة السابقة
            SELECT customer_balance_after_trip INTO v_prev_balance
            FROM public.trips
            WHERE customer_id = p_customer_id 
              AND trip_date < r.trip_date
            ORDER BY trip_date DESC, trip_id DESC
            LIMIT 1;

            -- إذا لم توجد رحلة سابقة، جلب من جدول العملاء
            IF v_prev_balance IS NULL THEN
                SELECT COALESCE(current_balance, 0) INTO v_prev_balance
                FROM public.customers
                WHERE customer_id = p_customer_id;
            END IF;

            -- تحديث الرحلة (بدون تشغيل التريجر مرة أخرى)
            UPDATE public.trips SET
                customer_balance_before_trip = v_prev_balance,
                customer_balance_after_trip = v_prev_balance + COALESCE(total_cost, 0)
            WHERE trip_id = r.trip_id;

            v_updated_count := v_updated_count + 1;
        END LOOP;
    END IF;

    -- نفس المنطق للمقاولين والسائقين...
    -- (يمكن إضافته لاحقاً عند الحاجة)

    RETURN 'تم تحديث ' || v_updated_count || ' رحلة بنجاح';
END;


-- Function: trg_compute_maintenance_total

BEGIN
    -- total_cost = oil_and_service_cost + tire_cost + other_expenses
    NEW.total_cost := COALESCE(NEW.oil_and_service_cost, 0) + 
                     COALESCE(NEW.tire_cost, 0) + 
                     COALESCE(NEW.other_expenses, 0);
    RETURN NEW;
END;


-- Function: verify_and_correct_balances

DECLARE
    r_trip RECORD;
    r_prev RECORD;
    v_expected_balance_before NUMERIC;
    v_expected_balance_after NUMERIC;
    v_expected_addition_before NUMERIC;
    v_expected_addition_after NUMERIC;
BEGIN
    -- جلب بيانات الرحلة
    SELECT * INTO r_trip FROM trips WHERE trip_id = p_trip_id;
    
    IF r_trip.customer_id IS NULL THEN
        RETURN QUERY SELECT 'customer'::TEXT, FALSE, 'No customer associated';
        RETURN;
    END IF;
    
    -- جلب الرحلة السابقة
    SELECT customer_balance_after, balance_addition_after INTO r_prev
    FROM trips 
    WHERE customer_id = r_trip.customer_id 
      AND (trip_date < r_trip.trip_date OR (trip_date = r_trip.trip_date AND trip_id < r_trip.trip_id))
    ORDER BY trip_date DESC, trip_id DESC 
    LIMIT 1;
    
    -- حساب الأرصدة المتوقعة
    IF r_prev IS NOT NULL THEN
        v_expected_balance_before := r_prev.customer_balance_after;
        v_expected_addition_before := r_prev.balance_addition_after;
    ELSE
        SELECT COALESCE(current_balance, 0), 0 
        INTO v_expected_balance_before, v_expected_addition_before
        FROM customers 
        WHERE customer_id = r_trip.customer_id;
    END IF;
    
    v_expected_balance_after := v_expected_balance_before + COALESCE(r_trip.total_cost, 0);
    v_expected_addition_after := v_expected_addition_before + COALESCE(r_trip.balance_addition, 0);
    
    -- التحقق من دقة الأرصدة
    IF r_trip.customer_balance_before IS DISTINCT FROM v_expected_balance_before OR
       r_trip.customer_balance_after IS DISTINCT FROM v_expected_balance_after OR
       r_trip.balance_addition_before IS DISTINCT FROM v_expected_addition_before OR
       r_trip.balance_addition_after IS DISTINCT FROM v_expected_addition_after THEN
        
        -- تصحيح الأرصدة
        UPDATE trips
        SET customer_balance_before = v_expected_balance_before,
            customer_balance_after = v_expected_balance_after,
            balance_addition_before = v_expected_addition_before,
            balance_addition_after = v_expected_addition_after,
            updated_at = NOW()
        WHERE trip_id = p_trip_id;
        
        RETURN QUERY SELECT 'customer'::TEXT, TRUE, 
            'Corrected: balance=' || v_expected_balance_before || '->' || v_expected_balance_after ||
            ', addition=' || v_expected_addition_before || '->' || v_expected_addition_after;
    ELSE
        RETURN QUERY SELECT 'customer'::TEXT, FALSE, 'Balances are correct';
    END IF;
END;


-- Function: trg_sync_vehicle_balance_on_maintenance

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
        -v_delta,
        NULL, -- p_customer_id
        NULL, -- p_driver_id
        NULL, -- p_contractor_id
        NEW.vehicle_number, -- p_vehicle_number
        NEW.id, -- p_reference_id
        'Maintenance cost for vehicle ' || NEW.vehicle_number -- p_description
    );

    RETURN NEW;
END;


-- Function: fn_get_setting_int

BEGIN
    RETURN (SELECT NULLIF(trim(value),'')::int FROM app_settings WHERE key = p_key LIMIT 1);
END;


-- Function: fn_calc_trip_costs

BEGIN
    RETURN (
        SELECT COALESCE(SUM(
            COALESCE(fuel_cost,0) + COALESCE(tolls,0) + COALESCE(driver_cost,0) + COALESCE(assistant_cost,0) +
            COALESCE(loading_cost,0) + COALESCE(tire_cost,0) + COALESCE(office_cost,0) + COALESCE(maintenance_cost,0) +
            COALESCE(general_expenses,0) + (CASE WHEN COALESCE(scale_bool,false) = false THEN COALESCE(scale_cost,0) ELSE 0 END) +
            COALESCE(tax,0)
        ),0)
        FROM transport_costs 
        WHERE trip_id = p_trip_id
    );
END;


-- Function: trg_validate_vehicle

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
            RAISE EXCEPTION 'المركبة رقم % غير مسجلة. سجّلها أولاً أو اجعل is_temporary_vehicle = TRUE', NEW.vehicle_number;
        END IF;
    END IF;
    
    RETURN NEW;
END;


-- Function: apply_balance_addition

DECLARE
    v_extra_contractor_id INT;
    v_delta NUMERIC(14,2);
    v_balance_before NUMERIC;
    v_balance_after NUMERIC;
BEGIN
    -- جلب contractor_id من الإعدادات
    v_extra_contractor_id := fn_get_setting_int('extra_diff_contractor_id');
    
    -- حساب الفرق في balance_addition
    IF TG_OP = 'INSERT' THEN
        v_delta := COALESCE(NEW.balance_addition, 0);
    ELSE
        v_delta := COALESCE(NEW.balance_addition, 0) - COALESCE(OLD.balance_addition, 0);
    END IF;
    
    -- إذا كان فيه تغيير و contractor موجود، نطبق التغيير
    IF v_delta <> 0 AND v_extra_contractor_id IS NOT NULL THEN
        -- جلب الرصيد الحالي
        SELECT current_balance INTO v_balance_before
        FROM contractors 
        WHERE contractor_id = v_extra_contractor_id;
        
        -- تحديث الرصيد
        UPDATE contractors 
        SET current_balance = current_balance + v_delta,
            updated_at = NOW()
        WHERE contractor_id = v_extra_contractor_id
        RETURNING current_balance INTO v_balance_after;
        
        -- تسجيل في balance_history
        INSERT INTO balance_history(
            contractor_id, transaction_type, reference_id, 
            amount, balance_before, balance_after, 
            description, created_at
        )
        VALUES (
            v_extra_contractor_id, 'balance_addition', NEW.trip_id,
            v_delta, v_balance_before, v_balance_after,
            'Balance addition from trip ' || NEW.trip_id, NOW()
        );
    END IF;
    
    RETURN NEW;
END;


-- Function: trg_smart_balance_snapshot

DECLARE
    v_prev_balance NUMERIC;
    v_prev_addition NUMERIC;
BEGIN
    -- للعملاء
    IF NEW.customer_id IS NOT NULL THEN
        -- جلب الرصيد السابق
        SELECT customer_balance_after, balance_addition_after 
        INTO v_prev_balance, v_prev_addition
        FROM trips 
        WHERE customer_id = NEW.customer_id 
          AND (trip_date < NEW.trip_date OR (trip_date = NEW.trip_date AND trip_id < NEW.trip_id))
        ORDER BY trip_date DESC, trip_id DESC 
        LIMIT 1;
        
        -- إذا لم توجد رحلة سابقة، نستخدم الرصيد الحالي
        IF v_prev_balance IS NULL THEN
            SELECT COALESCE(current_balance, 0), 0 
            INTO v_prev_balance, v_prev_addition
            FROM customers 
            WHERE customer_id = NEW.customer_id;
        END IF;
        
        -- تحديث الأرصدة في الرحلة
        NEW.customer_balance_before := v_prev_balance;
        NEW.customer_balance_after := v_prev_balance + COALESCE(NEW.total_cost, 0);
        NEW.balance_addition_before := v_prev_addition;
        NEW.balance_addition_after := v_prev_addition + COALESCE(NEW.balance_addition, 0);
    END IF;
    
    -- كرر نفس المنطق للسائقين والمقاولين والمركبات...
    
    RETURN NEW;
END;


-- Function: recalc_customer_trips_batch

DECLARE
    r RECORD;
    v_prev_balance NUMERIC := 0;
    v_prev_addition NUMERIC := 0;
    v_count INT := 0;
BEGIN
    -- جلب آخر رصيد قبل نقطة البداية
    SELECT customer_balance_after, balance_addition_after 
    INTO v_prev_balance, v_prev_addition
    FROM trips 
    WHERE customer_id = p_customer_id 
      AND (trip_date < p_from_date OR (trip_date = p_from_date AND trip_id < p_last_trip_id))
    ORDER BY trip_date DESC, trip_id DESC 
    LIMIT 1;
    
    -- إذا لم توجد رحلة سابقة، نستخدم الرصيد الحالي
    IF v_prev_balance IS NULL THEN
        SELECT COALESCE(current_balance, 0), 0 
        INTO v_prev_balance, v_prev_addition
        FROM customers 
        WHERE customer_id = p_customer_id;
    END IF;
    
    -- إعادة حساب الرحلات
    FOR r IN
        SELECT trip_id, total_cost, balance_addition
        FROM trips
        WHERE customer_id = p_customer_id
          AND (trip_date > p_from_date OR (trip_date = p_from_date AND trip_id >= p_last_trip_id))
        ORDER BY trip_date ASC, trip_id ASC
        LIMIT p_limit
    LOOP
        UPDATE trips
        SET customer_balance_before = v_prev_balance,
            customer_balance_after = v_prev_balance + COALESCE(r.total_cost, 0),
            balance_addition_before = v_prev_addition,
            balance_addition_after = v_prev_addition + COALESCE(r.balance_addition, 0),
            updated_at = NOW()
        WHERE trip_id = r.trip_id;
        
        v_prev_balance := v_prev_balance + COALESCE(r.total_cost, 0);
        v_prev_addition := v_prev_addition + COALESCE(r.balance_addition, 0);
        v_count := v_count + 1;
    END LOOP;
    
    -- تحديث الرصيد النهائي
    UPDATE customers 
    SET current_balance = v_prev_balance,
        updated_at = NOW()
    WHERE customer_id = p_customer_id;
    
    RETURN v_count;
END;


-- Function: trg_update_trip_costs_from_transport

DECLARE 
    v_total numeric(14,2);
    v_trip_id integer;
BEGIN
    -- تحديد trip_id بناءً على نوع العملية
    IF TG_OP = 'DELETE' THEN
        v_trip_id := OLD.trip_id;
    ELSE
        v_trip_id := NEW.trip_id;
    END IF;
    
    -- حساب التكاليف الإجمالية
    v_total := COALESCE(public.fn_calc_trip_costs(v_trip_id), 0);
    
    -- تحديث تكاليف الرحلة
    UPDATE public.trips 
    SET trip_costs = v_total, 
        updated_at = NOW()
    WHERE trip_id = v_trip_id;
    
    RETURN NULL;
END;


-- Function: trg_compute_total_cost

BEGIN
    -- total_cost = unit_price * billing_weight
    NEW.total_cost := COALESCE(NEW.unit_price, 0) * COALESCE(NEW.billing_weight, 0);
    RETURN NEW;
END;


-- Function: trg_compute_contractor_cost

BEGIN
    -- contractor_cost = contractor_billing * billing_weight
    NEW.contractor_cost := COALESCE(NEW.contractor_billing, 0) * COALESCE(NEW.billing_weight, 0);
    RETURN NEW;
END;


-- Function: trg_sync_trip_advance_from_costs

DECLARE
    v_delta numeric(14,2);
    v_cust integer; 
    v_drv integer; 
    v_cont integer; 
    v_drv_name text; 
    v_cust_name text;
BEGIN
    -- compute delta
    IF TG_OP = 'INSERT' THEN
        v_delta := COALESCE(NEW.advance, 0);
    ELSE
        v_delta := COALESCE(NEW.advance, 0) - COALESCE(OLD.advance, 0);
        IF v_delta = 0 THEN 
            RETURN NEW; 
        END IF;
    END IF;

    -- update trips.advance_payment
    UPDATE public.trips 
    SET advance_payment = COALESCE(NEW.advance, 0), 
        updated_at = NOW()
    WHERE trip_id = NEW.trip_id;

    -- fetch ids
    SELECT customer_id, driver_id, contractor_id 
    INTO v_cust, v_drv, v_cont 
    FROM public.trips 
    WHERE trip_id = NEW.trip_id;

    -- names for note
    SELECT d.driver_name, c.customer_name 
    INTO v_drv_name, v_cust_name
    FROM public.drivers d 
    JOIN public.customers c ON c.customer_id = v_cust
    WHERE d.driver_id = v_drv;

    -- record payment for the delta only; balances will be updated by payments trigger
    INSERT INTO public.payments(
        customer_id, driver_id, contractor_id, trip_id, 
        payment_amount, payment_type, payment_date, payment_method, created_at
    )
    VALUES (
        v_cust, v_drv, v_cont, NEW.trip_id, 
        v_delta, 'advance', CURRENT_DATE, 'cash', NOW()
    );

    -- append trip note
    UPDATE public.trips 
    SET notes = COALESCE(notes, '') || E'\nالسائق ' || COALESCE(v_drv_name, '') || 
                ' أخذ عهده بقيمة ' || COALESCE(NEW.advance, 0) || 
                ' من العميل ' || COALESCE(v_cust_name, '') || 
                ' بتاريخ ' || TO_CHAR(CURRENT_DATE, 'YYYY-MM-DD'),
        updated_at = NOW()
    WHERE trip_id = NEW.trip_id;

    RETURN NEW;
END;


-- Function: trg_snap_vehicle_maintenance_balances

DECLARE
    v_before NUMERIC; 
    v_after NUMERIC;
BEGIN
    IF NEW.vehicle_number IS NULL THEN 
        RETURN NEW; 
    END IF;

    SELECT vehicle_balance INTO v_before 
    FROM public.vehicles 
    WHERE vehicle_number = NEW.vehicle_number;
    
    v_after := v_before - COALESCE(NEW.total_cost, 0);

    NEW.vehicle_balance_before := v_before;
    NEW.vehicle_balance_after := v_after;

    RETURN NEW;
END;


-- Function: trg_snap_customer_on_total

DECLARE 
    v_delta NUMERIC(14,2); 
    v_after NUMERIC(14,2);
BEGIN
    IF NEW.customer_id IS NULL THEN 
        RETURN NEW; 
    END IF;
    
    IF TG_OP = 'INSERT' THEN
        v_delta := COALESCE(NEW.total_cost, 0);
    ELSE
        v_delta := COALESCE(NEW.total_cost, 0) - COALESCE(OLD.total_cost, 0);
    END IF;
    
    IF v_delta = 0 THEN 
        RETURN NEW; 
    END IF;
    
    SELECT COALESCE(current_balance, 0) INTO v_after 
    FROM public.customers 
    WHERE customer_id = NEW.customer_id;
    
    UPDATE public.trips
    SET customer_balance_after = v_after,
        customer_balance_before = v_after - v_delta
    WHERE trip_id = NEW.trip_id;
    
    RETURN NEW;
END;


-- Function: trg_snap_driver_on_fare

DECLARE 
    v_delta NUMERIC(14,2); 
    v_after NUMERIC(14,2);
BEGIN
    IF NEW.driver_id IS NULL THEN 
        RETURN NEW; 
    END IF;
    
    IF TG_OP = 'INSERT' THEN
        v_delta := COALESCE(NEW.driver_fare, 0);
    ELSE
        v_delta := COALESCE(NEW.driver_fare, 0) - COALESCE(OLD.driver_fare, 0);
    END IF;
    
    IF v_delta = 0 THEN 
        RETURN NEW; 
    END IF;
    
    SELECT COALESCE(current_balance, 0) INTO v_after 
    FROM public.drivers 
    WHERE driver_id = NEW.driver_id;
    
    UPDATE public.trips
    SET driver_balance_after = v_after,
        driver_balance_before = v_after - v_delta
    WHERE trip_id = NEW.trip_id;
    
    RETURN NEW;
END;


-- Function: trg_snap_contractor_on_cost

DECLARE 
    v_delta NUMERIC(14,2); 
    v_after NUMERIC(14,2);
BEGIN
    IF NEW.contractor_id IS NULL THEN 
        RETURN NEW; 
    END IF;
    
    IF TG_OP = 'INSERT' THEN
        v_delta := COALESCE(NEW.contractor_cost, 0);
    ELSE
        v_delta := COALESCE(NEW.contractor_cost, 0) - COALESCE(OLD.contractor_cost, 0);
    END IF;
    
    IF v_delta = 0 THEN 
        RETURN NEW; 
    END IF;
    
    SELECT COALESCE(current_balance, 0) INTO v_after 
    FROM public.contractors 
    WHERE contractor_id = NEW.contractor_id;
    
    UPDATE public.trips
    SET contractor_balance_after = v_after,
        contractor_balance_before = v_after - v_delta
    WHERE trip_id = NEW.trip_id;
    
    RETURN NEW;
END;


-- Function: trg_snap_vehicle_on_net

DECLARE 
    v_delta NUMERIC(14,2); 
    v_after NUMERIC(14,2);
BEGIN
    IF NEW.vehicle_number IS NULL OR COALESCE(NEW.is_temporary_vehicle, false) THEN 
        RETURN NEW; 
    END IF;
    
    IF TG_OP = 'INSERT' THEN
        v_delta := COALESCE(NEW.net_trip, 0);
    ELSE
        v_delta := COALESCE(NEW.net_trip, 0) - COALESCE(OLD.net_trip, 0);
    END IF;
    
    IF v_delta = 0 THEN 
        RETURN NEW; 
    END IF;
    
    SELECT COALESCE(vehicle_balance, 0) INTO v_after 
    FROM public.vehicles 
    WHERE vehicle_number = NEW.vehicle_number;
    
    UPDATE public.trips
    SET vehicle_balance_after = v_after,
        vehicle_balance_before = v_after - v_delta
    WHERE trip_id = NEW.trip_id;
    
    RETURN NEW;
END;


-- Function: trg_snap_on_advance_payment

DECLARE 
    v_adv_delta NUMERIC(14,2);
    v_c_after NUMERIC(14,2);
    v_d_after NUMERIC(14,2);
    v_k_after NUMERIC(14,2);
BEGIN
    v_adv_delta := COALESCE(NEW.advance_payment, 0) - COALESCE(OLD.advance_payment, 0);
    
    IF v_adv_delta = 0 THEN 
        RETURN NEW; 
    END IF;

    -- customer (payments reduce balance)
    IF NEW.customer_id IS NOT NULL THEN
        SELECT COALESCE(current_balance, 0) INTO v_c_after 
        FROM public.customers 
        WHERE customer_id = NEW.customer_id;
        
        UPDATE public.trips
        SET customer_balance_after = v_c_after,
            customer_balance_before = v_c_after - (-v_adv_delta) -- payment delta effect
        WHERE trip_id = NEW.trip_id;
    END IF;

    -- driver (advance reduces driver balance as liability)
    IF NEW.driver_id IS NOT NULL THEN
        SELECT COALESCE(current_balance, 0) INTO v_d_after 
        FROM public.drivers 
        WHERE driver_id = NEW.driver_id;
        
        UPDATE public.trips
        SET driver_balance_after = v_d_after,
            driver_balance_before = v_d_after - (-v_adv_delta)
        WHERE trip_id = NEW.trip_id;
    END IF;

    -- contractor (advance reduces contractor balance)
    IF NEW.contractor_id IS NOT NULL THEN
        SELECT COALESCE(current_balance, 0) INTO v_k_after 
        FROM public.contractors 
        WHERE contractor_id = NEW.contractor_id;
        
        UPDATE public.trips
        SET contractor_balance_after = v_k_after,
            contractor_balance_before = v_k_after - (-v_adv_delta)
        WHERE trip_id = NEW.trip_id;
    END IF;

    RETURN NEW;
END;


-- Function: trg_snap_payment_balances

DECLARE
    v_c_before NUMERIC; 
    v_c_after NUMERIC;
    v_k_before NUMERIC; 
    v_k_after NUMERIC;
    v_d_before NUMERIC; 
    v_d_after NUMERIC;
BEGIN
    -- العميل
    IF NEW.customer_id IS NOT NULL THEN
        SELECT current_balance INTO v_c_before 
        FROM public.customers 
        WHERE customer_id = NEW.customer_id;
        
        v_c_after := v_c_before - COALESCE(NEW.payment_amount, 0);
        
        NEW.customer_balance_before := v_c_before;
        NEW.customer_balance_after := v_c_after;
    END IF;

    -- المقاول
    IF NEW.contractor_id IS NOT NULL THEN
        SELECT current_balance INTO v_k_before 
        FROM public.contractors 
        WHERE contractor_id = NEW.contractor_id;
        
        v_k_after := v_k_before - COALESCE(NEW.payment_amount, 0);
        
        NEW.contractor_balance_before := v_k_before;
        NEW.contractor_balance_after := v_k_after;
    END IF;

    -- السائق
    IF NEW.driver_id IS NOT NULL THEN
        SELECT current_balance INTO v_d_before 
        FROM public.drivers 
        WHERE driver_id = NEW.driver_id;
        
        v_d_after := v_d_before - COALESCE(NEW.payment_amount, 0);
        
        NEW.driver_balance_before := v_d_before;
        NEW.driver_balance_after := v_d_after;
    END IF;

    RETURN NEW;
END;


-- Function: recalc_driver_trips_batch

DECLARE
    r RECORD;
    v_prev_balance NUMERIC := 0;
    v_count INT := 0;
BEGIN
    -- جلب آخر رصيد قبل نقطة البداية
    SELECT driver_balance_after INTO v_prev_balance
    FROM trips 
    WHERE driver_id = p_driver_id 
      AND (trip_date < p_from_date OR (trip_date = p_from_date AND trip_id < p_last_trip_id))
    ORDER BY trip_date DESC, trip_id DESC 
    LIMIT 1;
    
    -- إذا لم توجد رحلة سابقة، نستخدم الرصيد الحالي
    IF v_prev_balance IS NULL THEN
        SELECT COALESCE(current_balance, 0) INTO v_prev_balance
        FROM drivers 
        WHERE driver_id = p_driver_id;
    END IF;
    
    -- إعادة حساب الرحلات
    FOR r IN
        SELECT trip_id, driver_fare
        FROM trips
        WHERE driver_id = p_driver_id
          AND (trip_date > p_from_date OR (trip_date = p_from_date AND trip_id >= p_last_trip_id))
        ORDER BY trip_date ASC, trip_id ASC
        LIMIT p_limit
    LOOP
        UPDATE trips
        SET driver_balance_before = v_prev_balance,
            driver_balance_after = v_prev_balance + COALESCE(r.driver_fare, 0),
            updated_at = NOW()
        WHERE trip_id = r.trip_id;
        
        v_prev_balance := v_prev_balance + COALESCE(r.driver_fare, 0);
        v_count := v_count + 1;
    END LOOP;
    
    -- تحديث الرصيد النهائي
    UPDATE drivers 
    SET current_balance = v_prev_balance,
        updated_at = NOW()
    WHERE driver_id = p_driver_id;
    
    RETURN v_count;
END;


-- Function: recalc_contractor_trips_batch

DECLARE
    r RECORD;
    v_prev_balance NUMERIC := 0;
    v_count INT := 0;
BEGIN
    -- جلب آخر رصيد قبل نقطة البداية
    SELECT contractor_balance_after INTO v_prev_balance
    FROM trips 
    WHERE contractor_id = p_contractor_id 
      AND (trip_date < p_from_date OR (trip_date = p_from_date AND trip_id < p_last_trip_id))
    ORDER BY trip_date DESC, trip_id DESC 
    LIMIT 1;
    
    -- إذا لم توجد رحلة سابقة، نستخدم الرصيد الحالي
    IF v_prev_balance IS NULL THEN
        SELECT COALESCE(current_balance, 0) INTO v_prev_balance
        FROM contractors 
        WHERE contractor_id = p_contractor_id;
    END IF;
    
    -- إعادة حساب الرحلات
    FOR r IN
        SELECT trip_id, contractor_cost, trip_costs
        FROM trips
        WHERE contractor_id = p_contractor_id
          AND (trip_date > p_from_date OR (trip_date = p_from_date AND trip_id >= p_last_trip_id))
        ORDER BY trip_date ASC, trip_id ASC
        LIMIT p_limit
    LOOP
        UPDATE trips
        SET contractor_balance_before = v_prev_balance,
            contractor_balance_after = v_prev_balance + COALESCE(r.contractor_cost, 0) - COALESCE(r.trip_costs, 0),
            updated_at = NOW()
        WHERE trip_id = r.trip_id;
        
        v_prev_balance := v_prev_balance + COALESCE(r.contractor_cost, 0) - COALESCE(r.trip_costs, 0);
        v_count := v_count + 1;
    END LOOP;
    
    -- تحديث الرصيد النهائي
    UPDATE contractors 
    SET current_balance = v_prev_balance,
        updated_at = NOW()
    WHERE contractor_id = p_contractor_id;
    
    RETURN v_count;
END;


-- Function: recalc_vehicle_trips_batch

DECLARE
    r RECORD;
    v_prev_balance NUMERIC := 0;
    v_count INT := 0;
BEGIN
    -- جلب آخر رصيد قبل نقطة البداية
    SELECT vehicle_balance_after INTO v_prev_balance
    FROM trips 
    WHERE vehicle_number = p_vehicle_number 
      AND (trip_date < p_from_date OR (trip_date = p_from_date AND trip_id < p_last_trip_id))
    ORDER BY trip_date DESC, trip_id DESC 
    LIMIT 1;
    
    -- إذا لم توجد رحلة سابقة، نستخدم الرصيد الحالي
    IF v_prev_balance IS NULL THEN
        SELECT COALESCE(vehicle_balance, 0) INTO v_prev_balance
        FROM vehicles 
        WHERE vehicle_number = p_vehicle_number;
    END IF;
    
    -- إعادة حساب الرحلات
    FOR r IN
        SELECT trip_id, net_trip
        FROM trips
        WHERE vehicle_number = p_vehicle_number
          AND (trip_date > p_from_date OR (trip_date = p_from_date AND trip_id >= p_last_trip_id))
        ORDER BY trip_date ASC, trip_id ASC
        LIMIT p_limit
    LOOP
        UPDATE trips
        SET vehicle_balance_before = v_prev_balance,
            vehicle_balance_after = v_prev_balance + COALESCE(r.net_trip, 0),
            updated_at = NOW()
        WHERE trip_id = r.trip_id;
        
        v_prev_balance := v_prev_balance + COALESCE(r.net_trip, 0);
        v_count := v_count + 1;
    END LOOP;
    
    -- تحديث الرصيد النهائي
    UPDATE vehicles 
    SET vehicle_balance = v_prev_balance,
        updated_at = NOW()
    WHERE vehicle_number = p_vehicle_number;
    
    RETURN v_count;
END;


-- Function: log_balance_transaction

DECLARE
    v_balance_before NUMERIC;
    v_balance_after NUMERIC;
    v_current_balance NUMERIC;
BEGIN
    -- جلب الرصيد الحالي بناءً على نوع الكيان
    CASE p_entity_type
        WHEN 'customer' THEN
            SELECT COALESCE(current_balance, 0) INTO v_current_balance
            FROM customers WHERE customer_id = p_entity_id::INTEGER;
        WHEN 'driver' THEN
            SELECT COALESCE(current_balance, 0) INTO v_current_balance
            FROM drivers WHERE driver_id = p_entity_id::INTEGER;
        WHEN 'contractor' THEN
            SELECT COALESCE(current_balance, 0) INTO v_current_balance
            FROM contractors WHERE contractor_id = p_entity_id::INTEGER;
        WHEN 'vehicle' THEN
            SELECT COALESCE(vehicle_balance, 0) INTO v_current_balance
            FROM vehicles WHERE vehicle_number = p_entity_id;
        ELSE
            v_current_balance := 0;
    END CASE;
    
    v_balance_before := v_current_balance;
    v_balance_after := v_current_balance + p_amount;
    
    -- تسجيل الحركة في balance_history
    INSERT INTO balance_history(
        entity_type, entity_id, customer_id, driver_id, contractor_id, vehicle_number,
        transaction_type, reference_id, amount, balance_before, balance_after, description
    )
    VALUES (
        p_entity_type, p_entity_id, p_customer_id, p_driver_id, p_contractor_id, p_vehicle_number,
        p_transaction_type, p_reference_id, p_amount, v_balance_before, v_balance_after, p_description
    );
    
    -- تحديث الرصيد في الجدول الرئيسي
    CASE p_entity_type
        WHEN 'customer' THEN
            UPDATE customers SET current_balance = v_balance_after, updated_at = NOW()
            WHERE customer_id = p_entity_id::INTEGER;
        WHEN 'driver' THEN
            UPDATE drivers SET current_balance = v_balance_after, updated_at = NOW()
            WHERE driver_id = p_entity_id::INTEGER;
        WHEN 'contractor' THEN
            UPDATE contractors SET current_balance = v_balance_after, updated_at = NOW()
            WHERE contractor_id = p_entity_id::INTEGER;
        WHEN 'vehicle' THEN
            UPDATE vehicles SET vehicle_balance = v_balance_after, updated_at = NOW()
            WHERE vehicle_number = p_entity_id;
    END CASE;
END;


-- Function: apply_total_balance_addition

DECLARE
    v_extra_contractor_id INT;
    v_total_addition NUMERIC(14,2);
BEGIN
    -- جلب contractor_id من الإعدادات
    v_extra_contractor_id := fn_get_setting_int('extra_diff_contractor_id');
    
    IF v_extra_contractor_id IS NOT NULL THEN
        -- حساب مجموع balance_addition من كل الرحلات
        SELECT COALESCE(SUM(balance_addition), 0) INTO v_total_addition
        FROM trips;
        
        -- استخدام الـ function الجديدة لتسجيل الحركة
        PERFORM log_balance_transaction(
            'contractor', 
            v_extra_contractor_id::TEXT,
            'total_balance_addition',
            v_total_addition,
            NULL, -- p_customer_id
            NULL, -- p_driver_id
            v_extra_contractor_id, -- p_contractor_id
            NULL, -- p_vehicle_number
            NULL, -- p_reference_id
            'إجمالي balance addition من جميع الرحلات' -- p_description
        );
    END IF;
END;


-- Function: trg_handle_scale_cost

DECLARE
    v_trip_id INT;
    v_customer_id INT;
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
    
    -- حساب الدلتا
    IF v_new_bool AND NOT v_old_bool THEN
        v_delta := v_new_cost;
    ELSIF NOT v_new_bool AND v_old_bool THEN
        v_delta := -v_old_cost;
    ELSIF v_new_bool AND v_old_bool THEN
        v_delta := v_new_cost - v_old_cost;
    END IF;
    
    -- تطبيق التغيير على رصيد العميل
    IF v_customer_id IS NOT NULL AND v_delta <> 0 THEN
        -- استخدام الـ function الجديدة لتسجيل الحركة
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
    
    RETURN NEW;
END;


-- Function: trg_sync_driver_balance_on_fare

DECLARE 
    v_delta NUMERIC(14,2);
BEGIN
    v_delta := COALESCE(NEW.driver_fare, 0) - COALESCE(OLD.driver_fare, 0);
    
    IF v_delta = 0 OR NEW.driver_id IS NULL THEN 
        RETURN NEW; 
    END IF;
    
    -- استخدام الـ function الجديدة لتسجيل الحركة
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
        'Driver fare accrued for trip ' || NEW.trip_id -- p_description
    );
    
    RETURN NEW;
END;


-- Function: trg_sync_contractor_balance_on_cost

DECLARE 
    v_delta NUMERIC(14,2);
BEGIN
    v_delta := COALESCE(NEW.contractor_cost, 0) - COALESCE(OLD.contractor_cost, 0);
    
    IF v_delta = 0 OR NEW.contractor_id IS NULL THEN 
        RETURN NEW; 
    END IF;
    
    -- استخدام الـ function الجديدة لتسجيل الحركة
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


-- Function: trg_apply_payments_to_balances

DECLARE
    v_amt NUMERIC(14,2);
    v_sign INT := -1; -- payments reduce balances by default
    v_delta NUMERIC(14,2);
BEGIN
    IF TG_OP = 'INSERT' THEN
        v_delta := COALESCE(NEW.payment_amount, 0) * v_sign;
    ELSIF TG_OP = 'UPDATE' THEN
        v_delta := (COALESCE(NEW.payment_amount, 0) - COALESCE(OLD.payment_amount, 0)) * v_sign;
        IF v_delta = 0 AND COALESCE(NEW.payment_amount, 0) = COALESCE(OLD.payment_amount, 0) THEN
            RETURN NEW;
        END IF;
    ELSIF TG_OP = 'DELETE' THEN
        v_delta := COALESCE(OLD.payment_amount, 0) * -v_sign; -- revert reduction
    END IF;

    -- Customer
    IF (CASE WHEN TG_OP = 'DELETE' THEN OLD.customer_id ELSE NEW.customer_id END) IS NOT NULL THEN
        PERFORM log_balance_transaction(
            'customer', 
            (CASE WHEN TG_OP = 'DELETE' THEN OLD.customer_id ELSE NEW.customer_id END)::TEXT,
            'payment',
            v_delta,
            (CASE WHEN TG_OP = 'DELETE' THEN OLD.customer_id ELSE NEW.customer_id END), -- p_customer_id
            NULL, -- p_driver_id
            NULL, -- p_contractor_id
            NULL, -- p_vehicle_number
            (CASE WHEN TG_OP = 'DELETE' THEN OLD.payment_id ELSE NEW.payment_id END), -- p_reference_id
            'Payment applied' -- p_description
        );
    END IF;

    -- Driver
    IF (CASE WHEN TG_OP = 'DELETE' THEN OLD.driver_id ELSE NEW.driver_id END) IS NOT NULL THEN
        PERFORM log_balance_transaction(
            'driver', 
            (CASE WHEN TG_OP = 'DELETE' THEN OLD.driver_id ELSE NEW.driver_id END)::TEXT,
            'driver_payment',
            v_delta,
            NULL, -- p_customer_id
            (CASE WHEN TG_OP = 'DELETE' THEN OLD.driver_id ELSE NEW.driver_id END), -- p_driver_id
            NULL, -- p_contractor_id
            NULL, -- p_vehicle_number
            (CASE WHEN TG_OP = 'DELETE' THEN OLD.payment_id ELSE NEW.payment_id END), -- p_reference_id
            'Payment affecting driver balance' -- p_description
        );
    END IF;

    -- Contractor
    IF (CASE WHEN TG_OP = 'DELETE' THEN OLD.contractor_id ELSE NEW.contractor_id END) IS NOT NULL THEN
        PERFORM log_balance_transaction(
            'contractor', 
            (CASE WHEN TG_OP = 'DELETE' THEN OLD.contractor_id ELSE NEW.contractor_id END)::TEXT,
            'contractor_payment',
            v_delta,
            NULL, -- p_customer_id
            NULL, -- p_driver_id
            (CASE WHEN TG_OP = 'DELETE' THEN OLD.contractor_id ELSE NEW.contractor_id END), -- p_contractor_id
            NULL, -- p_vehicle_number
            (CASE WHEN TG_OP = 'DELETE' THEN OLD.payment_id ELSE NEW.payment_id END), -- p_reference_id
            'Payment affecting contractor balance' -- p_description
        );
    END IF;

    RETURN COALESCE(NEW, OLD);
END;


-- Trigger: update_objects_updated_at ON storage.objects
CREATE TRIGGER update_objects_updated_at BEFORE UPDATE ON storage.objects FOR EACH ROW EXECUTE FUNCTION storage.update_updated_at_column()

-- Trigger: tr_check_filters ON realtime.subscription
CREATE TRIGGER tr_check_filters BEFORE INSERT OR UPDATE ON realtime.subscription FOR EACH ROW EXECUTE FUNCTION realtime.subscription_check_filters()

-- Trigger: prefixes_delete_hierarchy ON storage.prefixes
CREATE TRIGGER prefixes_delete_hierarchy AFTER DELETE ON storage.prefixes FOR EACH ROW EXECUTE FUNCTION storage.delete_prefix_hierarchy_trigger()

-- Trigger: objects_insert_create_prefix ON storage.objects
CREATE TRIGGER objects_insert_create_prefix BEFORE INSERT ON storage.objects FOR EACH ROW EXECUTE FUNCTION storage.objects_insert_prefix_trigger()

-- Trigger: objects_delete_delete_prefix ON storage.objects
CREATE TRIGGER objects_delete_delete_prefix AFTER DELETE ON storage.objects FOR EACH ROW EXECUTE FUNCTION storage.delete_prefix_hierarchy_trigger()

-- Trigger: cron_job_cache_invalidate ON cron.job
CREATE TRIGGER cron_job_cache_invalidate AFTER INSERT OR DELETE OR UPDATE OR TRUNCATE ON cron.job FOR EACH STATEMENT EXECUTE FUNCTION cron.job_cache_invalidate()

-- Trigger: prefixes_create_hierarchy ON storage.prefixes
CREATE TRIGGER prefixes_create_hierarchy BEFORE INSERT ON storage.prefixes FOR EACH ROW WHEN ((pg_trigger_depth() < 1)) EXECUTE FUNCTION storage.prefixes_insert_trigger()

-- Trigger: objects_update_create_prefix ON storage.objects
CREATE TRIGGER objects_update_create_prefix BEFORE UPDATE ON storage.objects FOR EACH ROW WHEN (((new.name <> old.name) OR (new.bucket_id <> old.bucket_id))) EXECUTE FUNCTION storage.objects_update_prefix_trigger()

-- Trigger: enforce_bucket_name_length_trigger ON storage.buckets
CREATE TRIGGER enforce_bucket_name_length_trigger BEFORE INSERT OR UPDATE OF name ON storage.buckets FOR EACH ROW EXECUTE FUNCTION storage.enforce_bucket_name_length()

-- Trigger: trg_apply_balance_addition ON trips
CREATE TRIGGER trg_apply_balance_addition AFTER INSERT OR UPDATE OF balance_addition ON public.trips FOR EACH ROW EXECUTE FUNCTION apply_balance_addition()

-- Trigger: trg_compute_contractor_cost ON trips
CREATE TRIGGER trg_compute_contractor_cost BEFORE INSERT OR UPDATE OF contractor_billing, billing_weight ON public.trips FOR EACH ROW EXECUTE FUNCTION trg_compute_contractor_cost()

-- Trigger: trg_compute_net_trip_company_only ON trips
CREATE TRIGGER trg_compute_net_trip_company_only BEFORE INSERT OR UPDATE OF contractor_id, contractor_cost, trip_costs ON public.trips FOR EACH ROW EXECUTE FUNCTION trg_compute_net_trip_company_only()

-- Trigger: trg_compute_total_cost ON trips
CREATE TRIGGER trg_compute_total_cost BEFORE INSERT OR UPDATE OF unit_price, billing_weight ON public.trips FOR EACH ROW EXECUTE FUNCTION trg_compute_total_cost()

-- Trigger: trg_smart_balance_snapshot ON trips
CREATE TRIGGER trg_smart_balance_snapshot BEFORE INSERT OR UPDATE ON public.trips FOR EACH ROW EXECUTE FUNCTION trg_smart_balance_snapshot()

-- Trigger: trg_sync_contractor_balance_on_cost ON trips
CREATE TRIGGER trg_sync_contractor_balance_on_cost AFTER INSERT OR UPDATE OF contractor_cost ON public.trips FOR EACH ROW EXECUTE FUNCTION trg_sync_contractor_balance_on_cost()

-- Trigger: trg_sync_contractor_extra_diff ON trips
CREATE TRIGGER trg_sync_contractor_extra_diff AFTER INSERT OR UPDATE OF total_cost, contractor_cost ON public.trips FOR EACH ROW EXECUTE FUNCTION trg_sync_contractor_extra_diff()

-- Trigger: trg_sync_customer_balance_on_total ON trips
CREATE TRIGGER trg_sync_customer_balance_on_total AFTER INSERT OR UPDATE OF total_cost ON public.trips FOR EACH ROW EXECUTE FUNCTION trg_sync_customer_balance_on_total()

-- Trigger: trg_sync_driver_balance_on_fare ON trips
CREATE TRIGGER trg_sync_driver_balance_on_fare AFTER INSERT OR UPDATE OF driver_fare ON public.trips FOR EACH ROW EXECUTE FUNCTION trg_sync_driver_balance_on_fare()

-- Trigger: trg_sync_driver_cost_from_trip ON trips
CREATE TRIGGER trg_sync_driver_cost_from_trip AFTER UPDATE OF driver_fare ON public.trips FOR EACH ROW EXECUTE FUNCTION trg_sync_driver_cost_from_trip()

-- Trigger: trg_validate_vehicle ON trips
CREATE TRIGGER trg_validate_vehicle BEFORE INSERT OR UPDATE OF vehicle_number, is_temporary_vehicle ON public.trips FOR EACH ROW EXECUTE FUNCTION trg_validate_vehicle()

-- Trigger: trg_z_snap_contractor_on_cost ON trips
CREATE TRIGGER trg_z_snap_contractor_on_cost AFTER INSERT OR UPDATE OF contractor_cost ON public.trips FOR EACH ROW EXECUTE FUNCTION trg_snap_contractor_on_cost()

-- Trigger: trg_z_snap_customer_on_total ON trips
CREATE TRIGGER trg_z_snap_customer_on_total AFTER INSERT OR UPDATE OF total_cost ON public.trips FOR EACH ROW EXECUTE FUNCTION trg_snap_customer_on_total()

-- Trigger: trg_z_snap_driver_on_fare ON trips
CREATE TRIGGER trg_z_snap_driver_on_fare AFTER INSERT OR UPDATE OF driver_fare ON public.trips FOR EACH ROW EXECUTE FUNCTION trg_snap_driver_on_fare()

-- Trigger: trg_z_snap_on_advance_payment ON trips
CREATE TRIGGER trg_z_snap_on_advance_payment AFTER UPDATE OF advance_payment ON public.trips FOR EACH ROW EXECUTE FUNCTION trg_snap_on_advance_payment()

-- Trigger: trg_z_snap_vehicle_on_net ON trips
CREATE TRIGGER trg_z_snap_vehicle_on_net AFTER INSERT OR UPDATE OF net_trip ON public.trips FOR EACH ROW EXECUTE FUNCTION trg_snap_vehicle_on_net()

-- Trigger: trg_apply_payments_to_balances ON payments
CREATE TRIGGER trg_apply_payments_to_balances AFTER INSERT OR DELETE OR UPDATE ON public.payments FOR EACH ROW EXECUTE FUNCTION trg_apply_payments_to_balances()

-- Trigger: trg_snap_payment_balances ON payments
CREATE TRIGGER trg_snap_payment_balances BEFORE INSERT OR UPDATE OF payment_amount ON public.payments FOR EACH ROW EXECUTE FUNCTION trg_snap_payment_balances()

-- Trigger: trg_handle_scale_cost ON transport_costs
CREATE TRIGGER trg_handle_scale_cost AFTER INSERT OR UPDATE OF scale_cost, scale_bool ON public.transport_costs FOR EACH ROW EXECUTE FUNCTION trg_handle_scale_cost()

-- Trigger: trg_sync_driver_fare_from_cost ON transport_costs
CREATE TRIGGER trg_sync_driver_fare_from_cost AFTER UPDATE OF driver_cost ON public.transport_costs FOR EACH ROW EXECUTE FUNCTION trg_sync_driver_fare_from_cost()

-- Trigger: trg_sync_trip_advance_from_costs ON transport_costs
CREATE TRIGGER trg_sync_trip_advance_from_costs AFTER INSERT OR UPDATE OF advance ON public.transport_costs FOR EACH ROW EXECUTE FUNCTION trg_sync_trip_advance_from_costs()

-- Trigger: trg_update_trip_costs_from_transport ON transport_costs
CREATE TRIGGER trg_update_trip_costs_from_transport AFTER INSERT OR DELETE OR UPDATE ON public.transport_costs FOR EACH ROW EXECUTE FUNCTION trg_update_trip_costs_from_transport()

-- Trigger: trg_compute_maintenance_total ON vehicle_maintenances
CREATE TRIGGER trg_compute_maintenance_total BEFORE INSERT OR UPDATE ON public.vehicle_maintenances FOR EACH ROW EXECUTE FUNCTION trg_compute_maintenance_total()

-- Trigger: trg_snap_vehicle_maintenance_balances ON vehicle_maintenances
CREATE TRIGGER trg_snap_vehicle_maintenance_balances BEFORE INSERT OR UPDATE OF total_cost ON public.vehicle_maintenances FOR EACH ROW EXECUTE FUNCTION trg_snap_vehicle_maintenance_balances()

-- Trigger: trg_sync_vehicle_balance_on_maintenance ON vehicle_maintenances
CREATE TRIGGER trg_sync_vehicle_balance_on_maintenance AFTER INSERT OR UPDATE OF total_cost ON public.vehicle_maintenances FOR EACH ROW EXECUTE FUNCTION trg_sync_vehicle_balance_on_maintenance()