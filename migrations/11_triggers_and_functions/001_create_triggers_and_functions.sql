-- ============================================
-- Create / Refactor triggers and functions for trips (FULL LOGIC)
-- ============================================

-- Drop old triggers if re-running migration safely (ignore errors with IF EXISTS)
DROP TRIGGER IF EXISTS trg_calculate_trip_costs ON trips;
DROP TRIGGER IF EXISTS trg_update_balances_before_insert ON trips;
DROP TRIGGER IF EXISTS trg_update_balances_after_insert ON trips;
DROP FUNCTION IF EXISTS calculate_trip_costs();
DROP FUNCTION IF EXISTS update_balances_before_insert();
DROP FUNCTION IF EXISTS update_balances_after_insert();

-- Helper composite type for transport aggregation (optional future use)
-- CREATE TYPE trip_transport_costs_agg AS (
--     trip_costs numeric,
--     scale_bool boolean,
--     scale_cost numeric
-- );

-- Function: trips_before_insert
-- Responsibilities:
--  * Validate / adjust temporary vehicle
--  * Compute total_cost, contractor_cost
--  * Aggregate transport costs (excluding scale if scale_bool = true)
--  * Compute net_trip
--  * Capture *_balance_before snapshots (only if entities exist & not temporary vehicle)
--  * DO NOT mutate any balances here
CREATE OR REPLACE FUNCTION trips_before_insert() RETURNS TRIGGER AS $$
DECLARE
    tc RECORD;               -- row from transport_costs (if exists)
    v_exists BOOLEAN := FALSE;
BEGIN
    -- Ensure numeric nulls treated as zero later
    NEW.billing_weight      := COALESCE(NEW.billing_weight,0);
    NEW.unit_price          := COALESCE(NEW.unit_price,0);
    NEW.contractor_billing  := COALESCE(NEW.contractor_billing,0);

    -- Temporary vehicle handling
    IF COALESCE(NEW.is_temporary_vehicle,false) = false THEN
        -- user claims it's a registered vehicle -> verify
        SELECT 1 FROM vehicles WHERE vehicle_number = NEW.vehicle_number LIMIT 1 INTO v_exists;
        IF NOT v_exists THEN
            -- Auto mark as temporary if not found
            NEW.is_temporary_vehicle := true;
        END IF;
    END IF;

    -- Basic costs
    NEW.total_cost := NEW.billing_weight * NEW.unit_price;               -- customer billed
    NEW.contractor_cost := NEW.billing_weight * NEW.contractor_billing;  -- contractor share

    -- Fetch related transport_costs row (assume max one active per trip)
    SELECT tc.id,
           COALESCE(tc.fuel_cost,0) + COALESCE(tc.tolls,0) + COALESCE(tc.driver_cost,0) +
           COALESCE(tc.assistant_cost,0) + COALESCE(tc.loading_cost,0) + COALESCE(tc.tire_cost,0) +
           COALESCE(tc.office_cost,0) + COALESCE(tc.maintenance_cost,0) + COALESCE(tc.general_expenses,0) +
           COALESCE(tc.tax,0) AS base_costs,
           COALESCE(tc.scale_cost,0) AS scale_cost,
           COALESCE(tc.scale_bool,false) AS scale_bool,
           COALESCE(tc.advance,0) AS advance,
           COALESCE(tc.driver_cost,0) AS driver_cost
    INTO tc
    FROM transport_costs tc
    WHERE tc.trip_id = NEW.trip_id
    ORDER BY tc.id DESC
    LIMIT 1;

    -- Store driver_fare / advance from transport if provided (one–way sync at insert time)
    IF tc.driver_cost IS NOT NULL THEN
        NEW.driver_fare := tc.driver_cost;
    END IF;
    IF tc.advance IS NOT NULL THEN
        NEW.advance_payment := tc.advance;
    END IF;

    -- Trip operational costs (exclude scale if scale_bool = true)
    NEW.trip_costs := COALESCE(tc.base_costs,0);
    IF tc.scale_bool = false THEN
        NEW.trip_costs := NEW.trip_costs + COALESCE(tc.scale_cost,0);
    END IF;

    -- net_trip = contractor share - operational costs
    NEW.net_trip := NEW.contractor_cost - COALESCE(NEW.trip_costs,0);

    -- Capture BEFORE balances (snapshots) without modifying sources
    IF NEW.customer_id IS NOT NULL THEN
        SELECT current_balance INTO NEW.customer_balance_before FROM customers WHERE customer_id = NEW.customer_id;
    END IF;
    IF NEW.contractor_id IS NOT NULL THEN
        SELECT current_balance INTO NEW.contractor_balance_before FROM contractors WHERE contractor_id = NEW.contractor_id;
    END IF;
    IF NEW.driver_id IS NOT NULL THEN
        SELECT current_balance INTO NEW.driver_balance_before FROM drivers WHERE driver_id = NEW.driver_id;
    END IF;
    IF COALESCE(NEW.is_temporary_vehicle,true) = false THEN
        SELECT vehicle_balance INTO NEW.vehicle_balance_before FROM vehicles WHERE vehicle_number = NEW.vehicle_number;
    END IF;

    -- Initialize balance_addition related fields (will be filled AFTER insert when we adjust extra contractor)
    NEW.balance_addition := NULL;
    NEW.balance_addition_before := NULL;
    NEW.balance_addition_after := NULL;

    RETURN NEW;
END;
$$ LANGUAGE plpgsql;

-- Ensure old version of trigger is removed (idempotent reruns)
DO $$
BEGIN
    IF EXISTS (
        SELECT 1 FROM pg_trigger WHERE tgname='trg_trips_before_insert' AND tgrelid='public.trips'::regclass
    ) THEN
        EXECUTE 'DROP TRIGGER trg_trips_before_insert ON public.trips';
    END IF;
    EXECUTE 'CREATE TRIGGER trg_trips_before_insert BEFORE INSERT ON public.trips FOR EACH ROW EXECUTE FUNCTION trips_before_insert()';
END $$;

-- Function: trips_after_insert
-- Responsibilities:
--  * Apply financial impacts to entity balances
--  * Apply scale_cost to customer & contractor if scale_bool = true
--  * Deduct advance from customer & driver immediately (NOT a payment row)
--  * Add net_trip to vehicle if not temporary
--  * Compute / apply balance_addition difference to extra contractor
--  * Populate *_balance_after + balance_addition_* snapshots
--  * Augment notes with textual audit lines (if provided)
CREATE OR REPLACE FUNCTION trips_after_insert() RETURNS TRIGGER AS $$
DECLARE
    tc RECORD;
    cust_delta NUMERIC := 0;
    cont_delta NUMERIC := 0;
    drv_delta  NUMERIC := 0;
    veh_delta  NUMERIC := 0;
    diff_contractor_id INT;
    diff_before NUMERIC;
    diff_after  NUMERIC;
    scale_line TEXT;
    adv_line   TEXT;
    customer_name TEXT;
    contractor_name TEXT;
    driver_name TEXT;
BEGIN
    -- Re-fetch transport snapshot (same logic as before insert to know scale flags)
    SELECT COALESCE(scale_bool,false) AS scale_bool,
           COALESCE(scale_cost,0) AS scale_cost,
           COALESCE(driver_cost,0) AS driver_cost,
           COALESCE(advance,0) AS advance
    INTO tc
    FROM transport_costs
    WHERE trip_id = NEW.trip_id
    ORDER BY id DESC
    LIMIT 1;

    -- Deltas logic
    cust_delta := COALESCE(NEW.total_cost,0) - COALESCE(NEW.advance_payment,0);
    cont_delta := COALESCE(NEW.contractor_cost,0);
    drv_delta  := COALESCE(NEW.driver_fare,0) - COALESCE(NEW.advance_payment,0);
    veh_delta  := CASE WHEN COALESCE(NEW.is_temporary_vehicle,true) = false THEN COALESCE(NEW.net_trip,0) ELSE 0 END;

    IF tc.scale_bool = true THEN
        cust_delta := cust_delta + COALESCE(tc.scale_cost,0);
        cont_delta := cont_delta + COALESCE(tc.scale_cost,0);
    END IF;

    -- Apply to customer
    IF NEW.customer_id IS NOT NULL THEN
        UPDATE customers SET current_balance = current_balance + cust_delta WHERE customer_id = NEW.customer_id;
        SELECT current_balance INTO NEW.customer_balance_after FROM customers WHERE customer_id = NEW.customer_id;
    END IF;

    -- Apply to contractor
    IF NEW.contractor_id IS NOT NULL THEN
        UPDATE contractors SET current_balance = current_balance + cont_delta WHERE contractor_id = NEW.contractor_id;
        SELECT current_balance INTO NEW.contractor_balance_after FROM contractors WHERE contractor_id = NEW.contractor_id;
    END IF;

    -- Apply to driver
    IF NEW.driver_id IS NOT NULL THEN
        UPDATE drivers SET current_balance = current_balance + drv_delta WHERE driver_id = NEW.driver_id;
        SELECT current_balance INTO NEW.driver_balance_after FROM drivers WHERE driver_id = NEW.driver_id;
    END IF;

    -- Apply to vehicle
    IF veh_delta <> 0 THEN
        UPDATE vehicles SET vehicle_balance = vehicle_balance + veh_delta WHERE vehicle_number = NEW.vehicle_number;
        SELECT vehicle_balance INTO NEW.vehicle_balance_after FROM vehicles WHERE vehicle_number = NEW.vehicle_number;
        -- Optional: insert vehicle history row for trip earning
        INSERT INTO vehicle_balance_history (vehicle_number, reference_type, reference_id, amount, balance_before, balance_after, note, created_at)
        VALUES (NEW.vehicle_number,'trip',NEW.trip_id, veh_delta, NEW.vehicle_balance_before, NEW.vehicle_balance_after, 'Trip net impact', NOW());
    END IF;

    -- balance_addition logic (difference between billed customer and contractor)
    NEW.balance_addition := COALESCE(NEW.total_cost,0) - COALESCE(NEW.contractor_cost,0);
    IF NEW.balance_addition <> 0 THEN
        SELECT value::int INTO diff_contractor_id FROM app_settings WHERE key = 'extra_diff_contractor_id' LIMIT 1;
        IF diff_contractor_id IS NOT NULL THEN
            SELECT current_balance INTO diff_before FROM contractors WHERE contractor_id = diff_contractor_id;
            UPDATE contractors SET current_balance = current_balance + NEW.balance_addition WHERE contractor_id = diff_contractor_id;
            SELECT current_balance INTO diff_after FROM contractors WHERE contractor_id = diff_contractor_id;
            NEW.balance_addition_before := diff_before;
            NEW.balance_addition_after  := diff_after;
        END IF;
    END IF;

    -- Build notes lines
    IF NEW.advance_payment IS NOT NULL AND NEW.advance_payment > 0 THEN
        SELECT customer_name INTO customer_name FROM customers WHERE customer_id = NEW.customer_id;
        SELECT driver_name INTO driver_name FROM drivers WHERE driver_id = NEW.driver_id;
        adv_line := format('Advance %.2f from customer %s to driver %s', NEW.advance_payment, COALESCE(customer_name,'?'), COALESCE(driver_name,'?'));
    END IF;
    IF tc.scale_bool = true AND COALESCE(tc.scale_cost,0) > 0 THEN
        SELECT customer_name INTO customer_name FROM customers WHERE customer_id = NEW.customer_id;
        SELECT contractor_name INTO contractor_name FROM contractors WHERE contractor_id = NEW.contractor_id;
        scale_line := format('Scale cost %.2f charged to customer %s & contractor %s', tc.scale_cost, COALESCE(customer_name,'?'), COALESCE(contractor_name,'?'));
    END IF;

    IF adv_line IS NOT NULL OR scale_line IS NOT NULL THEN
        UPDATE trips SET notes = trim(both E'\n' FROM concat_ws(E'\n', COALESCE(notes,''), COALESCE(adv_line,''), COALESCE(scale_line,'')))
        WHERE trip_id = NEW.trip_id;
    END IF;

    RETURN NEW;
END;
$$ LANGUAGE plpgsql;

DO $$
BEGIN
    IF EXISTS (
        SELECT 1 FROM pg_trigger WHERE tgname='trg_trips_after_insert' AND tgrelid='public.trips'::regclass
    ) THEN
        EXECUTE 'DROP TRIGGER trg_trips_after_insert ON public.trips';
    END IF;
    EXECUTE 'CREATE TRIGGER trg_trips_after_insert AFTER INSERT ON public.trips FOR EACH ROW EXECUTE FUNCTION trips_after_insert()';
END $$;

-- TODO (separate migration file): AFTER UPDATE trigger on trips to sync driver_fare & advance_payment back to transport_costs if changed.
