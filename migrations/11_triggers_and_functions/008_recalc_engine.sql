-- ============================================
-- Recalculation Engine (batch processing)
-- ============================================
-- This function processes pending recalc_jobs in batches.
-- It walks forward from the smallest start_* id across trips, payments, maintenances
-- and recomputes snapshots & balances deterministically.

-- Add advisory lock + wrapper loop
CREATE OR REPLACE FUNCTION start_recalculation(p_job_id BIGINT DEFAULT NULL, p_batch_size INT DEFAULT 30)
RETURNS TEXT AS $$
DECLARE
    v_job RECORD;
    v_processed INT := 0;
    v_locked BOOLEAN;
BEGIN
    -- Try get advisory lock (single runner)
    SELECT pg_try_advisory_lock(78234101) INTO v_locked;
    IF NOT v_locked THEN
        RETURN 'LOCKED';
    END IF;

    BEGIN
        IF p_job_id IS NULL THEN
            SELECT * INTO v_job FROM recalc_jobs WHERE status IN ('pending','in_progress') ORDER BY job_id ASC LIMIT 1;
        ELSE
            SELECT * INTO v_job FROM recalc_jobs WHERE job_id = p_job_id;
        END IF;
        IF NOT FOUND THEN
            PERFORM pg_advisory_unlock(78234101);
            RETURN 'NO_JOB';
        END IF;

        IF v_job.status = 'pending' THEN
            UPDATE recalc_jobs SET status='in_progress', updated_at=NOW() WHERE job_id=v_job.job_id;
            v_job.status := 'in_progress';
        END IF;

        -- Disable triggers
        EXECUTE 'ALTER TABLE public.trips DISABLE TRIGGER USER';
        EXECUTE 'ALTER TABLE public.payments DISABLE TRIGGER USER';
        EXECUTE 'ALTER TABLE public.vehicle_maintenances DISABLE TRIGGER USER';

        -- Trips batch
        IF v_job.current_trip_id IS NOT NULL THEN
            FOR trip_row IN (
                SELECT * FROM trips WHERE trip_id >= v_job.current_trip_id ORDER BY trip_id ASC LIMIT p_batch_size
            ) LOOP
                UPDATE trips t SET
                    customer_balance_before = (SELECT current_balance FROM customers c WHERE c.customer_id = t.customer_id),
                    contractor_balance_before = (SELECT current_balance FROM contractors c2 WHERE c2.contractor_id = t.contractor_id),
                    driver_balance_before = (SELECT current_balance FROM drivers d WHERE d.driver_id = t.driver_id),
                    vehicle_balance_before = CASE WHEN COALESCE(t.is_temporary_vehicle,true)=false THEN (SELECT vehicle_balance FROM vehicles v WHERE v.vehicle_number=t.vehicle_number) ELSE NULL END
                WHERE t.trip_id = trip_row.trip_id;

                DO $$ DECLARE scale_bool BOOLEAN:=false; scale_cost NUMERIC:=0; cust_delta NUMERIC:=0; cont_delta NUMERIC:=0; drv_delta NUMERIC:=0; veh_delta NUMERIC:=0; diff_contractor_id INT; BEGIN
                    SELECT COALESCE(scale_bool,false), COALESCE(scale_cost,0) INTO scale_bool, scale_cost FROM transport_costs WHERE trip_id = trip_row.trip_id ORDER BY id DESC LIMIT 1;
                    cust_delta := COALESCE(trip_row.total_cost,0) - COALESCE(trip_row.advance_payment,0);
                    cont_delta := COALESCE(trip_row.contractor_cost,0);
                    drv_delta  := COALESCE(trip_row.driver_fare,0) - COALESCE(trip_row.advance_payment,0);
                    IF scale_bool THEN
                        cust_delta := cust_delta + scale_cost;
                        cont_delta := cont_delta + scale_cost;
                    END IF;
                    IF trip_row.customer_id IS NOT NULL THEN UPDATE customers SET current_balance = current_balance + cust_delta WHERE customer_id = trip_row.customer_id; END IF;
                    IF trip_row.contractor_id IS NOT NULL THEN UPDATE contractors SET current_balance = current_balance + cont_delta WHERE contractor_id = trip_row.contractor_id; END IF;
                    IF trip_row.driver_id IS NOT NULL THEN UPDATE drivers SET current_balance = current_balance + drv_delta WHERE driver_id = trip_row.driver_id; END IF;
                    IF COALESCE(trip_row.is_temporary_vehicle,true)=false THEN
                        veh_delta := COALESCE(trip_row.net_trip,0);
                        UPDATE vehicles SET vehicle_balance = vehicle_balance + veh_delta WHERE vehicle_number = trip_row.vehicle_number;
                    END IF;
                    IF trip_row.balance_addition IS NOT NULL THEN
                        SELECT value::int INTO diff_contractor_id FROM app_settings WHERE key='extra_diff_contractor_id' LIMIT 1;
                        IF diff_contractor_id IS NOT NULL THEN
                            UPDATE contractors SET current_balance = current_balance + trip_row.balance_addition WHERE contractor_id = diff_contractor_id;
                        END IF;
                    END IF;
                END $$;

                UPDATE trips t SET
                    customer_balance_after = (SELECT current_balance FROM customers c WHERE c.customer_id = t.customer_id),
                    contractor_balance_after = (SELECT current_balance FROM contractors c2 WHERE c2.contractor_id = t.contractor_id),
                    driver_balance_after = (SELECT current_balance FROM drivers d WHERE d.driver_id = t.driver_id),
                    vehicle_balance_after = CASE WHEN COALESCE(t.is_temporary_vehicle,true)=false THEN (SELECT vehicle_balance FROM vehicles v WHERE v.vehicle_number=t.vehicle_number) ELSE NULL END
                WHERE t.trip_id = trip_row.trip_id;

                v_job.current_trip_id := trip_row.trip_id + 1;
                v_processed := v_processed + 1;
            END LOOP;
        END IF;

        -- Payments batch
        IF v_job.current_payment_id IS NOT NULL THEN
            FOR pay_row IN (
                SELECT * FROM payments WHERE payment_id >= v_job.current_payment_id ORDER BY payment_id ASC LIMIT p_batch_size
            ) LOOP
                UPDATE payments p SET
                    customer_balance_before = (SELECT current_balance FROM customers c WHERE c.customer_id = p.customer_id),
                    contractor_balance_before = (SELECT current_balance FROM contractors c2 WHERE c2.contractor_id = p.contractor_id),
                    driver_balance_before = (SELECT current_balance FROM drivers d WHERE d.driver_id = p.driver_id)
                WHERE p.payment_id = pay_row.payment_id;
                DO $$ BEGIN
                    IF pay_row.customer_id IS NOT NULL THEN UPDATE customers SET current_balance = current_balance - COALESCE(pay_row.payment_amount,0) WHERE customer_id = pay_row.customer_id; END IF;
                    IF pay_row.contractor_id IS NOT NULL THEN UPDATE contractors SET current_balance = current_balance - COALESCE(pay_row.payment_amount,0) WHERE contractor_id = pay_row.contractor_id; END IF;
                    IF pay_row.driver_id IS NOT NULL THEN UPDATE drivers SET current_balance = current_balance - COALESCE(pay_row.payment_amount,0) WHERE driver_id = pay_row.driver_id; END IF;
                END $$;
                UPDATE payments p SET
                    customer_balance_after = (SELECT current_balance FROM customers c WHERE c.customer_id = p.customer_id),
                    contractor_balance_after = (SELECT current_balance FROM contractors c2 WHERE c2.contractor_id = p.contractor_id),
                    driver_balance_after = (SELECT current_balance FROM drivers d WHERE d.driver_id = p.driver_id)
                WHERE p.payment_id = pay_row.payment_id;
                v_job.current_payment_id := pay_row.payment_id + 1;
                v_processed := v_processed + 1;
            END LOOP;
        END IF;

        -- Maintenance batch
        IF v_job.current_maintenance_id IS NOT NULL THEN
            FOR m_row IN (
                SELECT * FROM vehicle_maintenances WHERE id >= v_job.current_maintenance_id ORDER BY id ASC LIMIT p_batch_size
            ) LOOP
                UPDATE vehicle_maintenances vm SET
                    vehicle_balance_before = (SELECT vehicle_balance FROM vehicles v WHERE v.vehicle_number = vm.vehicle_number)
                WHERE vm.id = m_row.id;
                DO $$ BEGIN
                    UPDATE vehicles SET vehicle_balance = vehicle_balance - COALESCE(m_row.total_cost,0) WHERE vehicle_number = m_row.vehicle_number;
                END $$;
                UPDATE vehicle_maintenances vm SET
                    vehicle_balance_after = (SELECT vehicle_balance FROM vehicles v WHERE v.vehicle_number = vm.vehicle_number)
                WHERE vm.id = m_row.id;
                v_job.current_maintenance_id := m_row.id + 1;
                v_processed := v_processed + 1;
            END LOOP;
        END IF;

        IF NOT EXISTS (SELECT 1 FROM trips WHERE trip_id >= v_job.current_trip_id) AND
           NOT EXISTS (SELECT 1 FROM payments WHERE payment_id >= v_job.current_payment_id) AND
           NOT EXISTS (SELECT 1 FROM vehicle_maintenances WHERE id >= v_job.current_maintenance_id) THEN
            UPDATE recalc_jobs SET status='completed', updated_at=NOW() WHERE job_id=v_job.job_id;
            EXECUTE 'ALTER TABLE public.trips ENABLE TRIGGER USER';
            EXECUTE 'ALTER TABLE public.payments ENABLE TRIGGER USER';
            EXECUTE 'ALTER TABLE public.vehicle_maintenances ENABLE TRIGGER USER';
            PERFORM pg_advisory_unlock(78234101);
            RETURN 'DONE';
        ELSE
            UPDATE recalc_jobs SET
                current_trip_id = v_job.current_trip_id,
                current_payment_id = v_job.current_payment_id,
                current_maintenance_id = v_job.current_maintenance_id,
                updated_at = NOW()
            WHERE job_id = v_job.job_id;
            PERFORM pg_advisory_unlock(78234101);
            RETURN 'BATCH_'||v_processed;
        END IF;
    EXCEPTION WHEN OTHERS THEN
        -- Ensure triggers re-enabled + unlock
        EXECUTE 'ALTER TABLE public.trips ENABLE TRIGGER USER';
        EXECUTE 'ALTER TABLE public.payments ENABLE TRIGGER USER';
        EXECUTE 'ALTER TABLE public.vehicle_maintenances ENABLE TRIGGER USER';
        PERFORM pg_advisory_unlock(78234101);
        RAISE;
    END;
END;
$$ LANGUAGE plpgsql;

-- Wrapper: loop until done (capped iterations)
CREATE OR REPLACE FUNCTION run_recalc_loop(p_job_id BIGINT DEFAULT NULL, p_batch_size INT DEFAULT 30, p_max_loops INT DEFAULT 50)
RETURNS TEXT AS $$
DECLARE
    v_status TEXT;
    i INT := 0;
BEGIN
    LOOP
        i := i + 1;
        SELECT start_recalculation(p_job_id, p_batch_size) INTO v_status;
        EXIT WHEN v_status IN ('DONE','NO_JOB','LOCKED') OR i >= p_max_loops;
    END LOOP;
    RETURN v_status || '_LOOPS_'|| i;
END;
$$ LANGUAGE plpgsql;
