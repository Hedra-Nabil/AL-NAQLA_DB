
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