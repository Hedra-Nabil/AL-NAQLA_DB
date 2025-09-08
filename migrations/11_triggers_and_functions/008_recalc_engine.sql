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
    -- Trip loop calculation vars
    trip_scale_bool BOOLEAN;
    trip_scale_cost NUMERIC;
    transport_base_costs NUMERIC; -- مجموع تكاليف التشغيل بدون scale لو scale_bool=true
    recalc_total_cost NUMERIC;
    recalc_contractor_cost NUMERIC;
    recalc_trip_costs NUMERIC;
    recalc_net_trip NUMERIC;
    cust_delta NUMERIC;
    cont_delta NUMERIC;
    drv_delta NUMERIC;
    veh_delta NUMERIC;
    diff_contractor_id INT;
    -- Loop row holders
    trip_row RECORD;
    pay_row RECORD;
    m_row RECORD;
    -- balance_addition vars
    addition_before NUMERIC;
    addition_after  NUMERIC;
    computed_addition NUMERIC;
    existing_addition NUMERIC; -- القيمة الحالية بالجدول لتجنب تكرار التأثير
    diff_calc NUMERIC;         -- الفرق المحسوب (total - contractor)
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

                -- Unified chronological batch (merge trips/payments/maintenances by created_at)
                FOR trip_row IN (
                        SELECT * FROM (
                                SELECT 'trip' AS ev_type, t.trip_id AS ev_id, t.created_at AS ev_created_at
                                    FROM trips t
                                    WHERE (v_job.current_trip_id IS NULL OR t.trip_id >= v_job.current_trip_id)
                                UNION ALL
                                SELECT 'payment', p.payment_id, p.created_at
                                    FROM payments p
                                    WHERE (v_job.current_payment_id IS NULL OR p.payment_id >= v_job.current_payment_id)
                                UNION ALL
                                SELECT 'maintenance', m.id, m.created_at
                                    FROM vehicle_maintenances m
                                    WHERE (v_job.current_maintenance_id IS NULL OR m.id >= v_job.current_maintenance_id)
                        ) ev
                        WHERE (v_job.last_event_created_at IS NULL OR ev.ev_created_at >= v_job.last_event_created_at)
                        ORDER BY ev_created_at, ev_type
                        LIMIT p_batch_size
                ) LOOP
                        -- Decide processing by type
                        IF trip_row.ev_type = 'trip' THEN
                                SELECT * INTO trip_row FROM trips WHERE trip_id = trip_row.ev_id;
                UPDATE trips t SET
                    customer_balance_before = (SELECT current_balance FROM customers c WHERE c.customer_id = t.customer_id),
                    contractor_balance_before = (SELECT current_balance FROM contractors c2 WHERE c2.contractor_id = t.contractor_id),
                    driver_balance_before = (SELECT current_balance FROM drivers d WHERE d.driver_id = t.driver_id),
                    vehicle_balance_before = CASE WHEN COALESCE(t.is_temporary_vehicle,true)=false THEN (SELECT vehicle_balance FROM vehicles v WHERE v.vehicle_number=t.vehicle_number) ELSE NULL END
                WHERE t.trip_id = trip_row.trip_id;
                -- Recompute financial deltas inline (replacement for invalid nested DO block)
                trip_scale_bool := false;
                trip_scale_cost := 0;
                cust_delta := 0; cont_delta := 0; drv_delta := 0; veh_delta := 0; diff_contractor_id := NULL;
                SELECT COALESCE(scale_bool,false) AS scale_bool,
                       COALESCE(scale_cost,0) AS scale_cost,
                       (COALESCE(fuel_cost,0) + COALESCE(tolls,0) + COALESCE(driver_cost,0) +
                        COALESCE(assistant_cost,0) + COALESCE(loading_cost,0) + COALESCE(tire_cost,0) +
                        COALESCE(office_cost,0) + COALESCE(maintenance_cost,0) + COALESCE(general_expenses,0) +
                        COALESCE(tax,0)) AS base_costs
                  INTO trip_scale_bool, trip_scale_cost, transport_base_costs
                FROM transport_costs WHERE trip_id = trip_row.trip_id ORDER BY id DESC LIMIT 1;

                -- إعادة احتساب القيم المشتقة مثل التريجر BEFORE INSERT
                recalc_total_cost := COALESCE(trip_row.billing_weight,0) * COALESCE(trip_row.unit_price,0);
                recalc_contractor_cost := COALESCE(trip_row.billing_weight,0) * COALESCE(trip_row.contractor_billing,0);
                recalc_trip_costs := COALESCE(transport_base_costs,0);
                IF trip_scale_bool = false THEN
                    recalc_trip_costs := recalc_trip_costs + COALESCE(trip_scale_cost,0);
                END IF;
                recalc_net_trip := recalc_contractor_cost - recalc_trip_costs;

                -- لو القيم المخزنة مختلفة نُحدِّثها (تصحيح للصفوف التي دخلت أثناء تعطيل التريجرات)
                IF trip_row.total_cost IS DISTINCT FROM recalc_total_cost
                   OR trip_row.contractor_cost IS DISTINCT FROM recalc_contractor_cost
                   OR trip_row.trip_costs IS DISTINCT FROM recalc_trip_costs
                   OR trip_row.net_trip IS DISTINCT FROM recalc_net_trip THEN
                    UPDATE trips SET
                        total_cost = recalc_total_cost,
                        contractor_cost = recalc_contractor_cost,
                        trip_costs = recalc_trip_costs,
                        net_trip = recalc_net_trip
                    WHERE trip_id = trip_row.trip_id;
                    -- عدّل نسخة الحلقة للقيم الجديدة (لنفس الدورة)
                    trip_row.total_cost := recalc_total_cost;
                    trip_row.contractor_cost := recalc_contractor_cost;
                    trip_row.trip_costs := recalc_trip_costs;
                    trip_row.net_trip := recalc_net_trip;
                END IF;

                cust_delta := COALESCE(trip_row.total_cost,0) - COALESCE(trip_row.advance_payment,0);
                cont_delta := COALESCE(trip_row.contractor_cost,0);
                drv_delta  := COALESCE(trip_row.driver_fare,0) - COALESCE(trip_row.advance_payment,0);
                IF trip_scale_bool THEN
                    cust_delta := cust_delta + trip_scale_cost;
                    cont_delta := cont_delta + trip_scale_cost;
                END IF;

                IF trip_row.customer_id IS NOT NULL THEN
                    UPDATE customers SET current_balance = current_balance + cust_delta WHERE customer_id = trip_row.customer_id;
                END IF;
                IF trip_row.contractor_id IS NOT NULL THEN
                    UPDATE contractors SET current_balance = current_balance + cont_delta WHERE contractor_id = trip_row.contractor_id;
                END IF;
                IF trip_row.driver_id IS NOT NULL THEN
                    UPDATE drivers SET current_balance = current_balance + drv_delta WHERE driver_id = trip_row.driver_id;
                END IF;
                IF COALESCE(trip_row.is_temporary_vehicle,true)=false THEN
                    veh_delta := COALESCE(trip_row.net_trip,0);
                    UPDATE vehicles SET vehicle_balance = vehicle_balance + veh_delta WHERE vehicle_number = trip_row.vehicle_number;
                END IF;
                -- إعادة حساب الفرق (حتى لو كان موجود لتأكيد التطابق)
                existing_addition := trip_row.balance_addition; -- ممكن تكون NULL أو 0
                diff_calc := COALESCE(trip_row.total_cost,0) - COALESCE(trip_row.contractor_cost,0);
                IF diff_calc IS NULL THEN diff_calc := 0; END IF;

                -- نُطَبِّق فقط لو الفرق غير صفر والحالي NULL أو صفر (حتى لا نكرر الزيادة على المقاول الخاص بالفرق)
                IF diff_calc <> 0 AND COALESCE(existing_addition,0) = 0 THEN
                    computed_addition := diff_calc;
                    SELECT value::int INTO diff_contractor_id FROM app_settings WHERE key='extra_diff_contractor_id' LIMIT 1;
                    IF diff_contractor_id IS NOT NULL THEN
                        SELECT current_balance INTO addition_before FROM contractors WHERE contractor_id = diff_contractor_id;
                        UPDATE contractors SET current_balance = current_balance + computed_addition WHERE contractor_id = diff_contractor_id;
                        SELECT current_balance INTO addition_after FROM contractors WHERE contractor_id = diff_contractor_id;
                        UPDATE trips SET
                            balance_addition = computed_addition,
                            balance_addition_before = addition_before,
                            balance_addition_after  = addition_after
                        WHERE trip_id = trip_row.trip_id;
                    ELSE
                        -- لا يوجد مقاول فرق مُعَرَّف، نخزن فقط القيمة ولا نغير أي أرصدة
                        UPDATE trips SET balance_addition = computed_addition WHERE trip_id = trip_row.trip_id;
                    END IF;
                ELSIF diff_calc <> 0 AND existing_addition IS NOT NULL AND existing_addition <> diff_calc THEN
                    -- حالة نادرة: القيمة المخزنة تختلف عن الفرق المتوقع (ربما تغيير في البيانات). يمكن (اختياري) تسوية الفرق.
                    -- لا نعدل رصيد المقاول هنا لحمايته من ازدواج؛ فقط نُحدِّث الحقل ليتطابق.
                    UPDATE trips SET balance_addition = diff_calc WHERE trip_id = trip_row.trip_id;
                END IF;

                UPDATE trips t SET
                    customer_balance_after = (SELECT current_balance FROM customers c WHERE c.customer_id = t.customer_id),
                    contractor_balance_after = (SELECT current_balance FROM contractors c2 WHERE c2.contractor_id = t.contractor_id),
                    driver_balance_after = (SELECT current_balance FROM drivers d WHERE d.driver_id = t.driver_id),
                    vehicle_balance_after = CASE WHEN COALESCE(t.is_temporary_vehicle,true)=false THEN (SELECT vehicle_balance FROM vehicles v WHERE v.vehicle_number=t.vehicle_number) ELSE NULL END
                WHERE t.trip_id = trip_row.trip_id;

                v_job.current_trip_id := trip_row.trip_id + 1;
                v_job.last_event_created_at := trip_row.created_at; v_job.last_event_type := 'trip'; v_job.last_event_id := trip_row.trip_id;
                v_processed := v_processed + 1;
            ELSIF trip_row.ev_type = 'payment' THEN
                SELECT * INTO pay_row FROM payments WHERE payment_id = trip_row.ev_id;
                UPDATE payments p SET
                    customer_balance_before = (SELECT current_balance FROM customers c WHERE c.customer_id = p.customer_id),
                    contractor_balance_before = (SELECT current_balance FROM contractors c2 WHERE c2.contractor_id = p.contractor_id),
                    driver_balance_before = (SELECT current_balance FROM drivers d WHERE d.driver_id = p.driver_id)
                WHERE p.payment_id = pay_row.payment_id;
                IF pay_row.customer_id IS NOT NULL THEN
                    UPDATE customers SET current_balance = current_balance - COALESCE(pay_row.payment_amount,0) WHERE customer_id = pay_row.customer_id;
                END IF;
                IF pay_row.contractor_id IS NOT NULL THEN
                    UPDATE contractors SET current_balance = current_balance - COALESCE(pay_row.payment_amount,0) WHERE contractor_id = pay_row.contractor_id;
                END IF;
                IF pay_row.driver_id IS NOT NULL THEN
                    UPDATE drivers SET current_balance = current_balance - COALESCE(pay_row.payment_amount,0) WHERE driver_id = pay_row.driver_id;
                END IF;
                UPDATE payments p SET
                    customer_balance_after = (SELECT current_balance FROM customers c WHERE c.customer_id = p.customer_id),
                    contractor_balance_after = (SELECT current_balance FROM contractors c2 WHERE c2.contractor_id = p.contractor_id),
                    driver_balance_after = (SELECT current_balance FROM drivers d WHERE d.driver_id = p.driver_id)
                WHERE p.payment_id = pay_row.payment_id;
                v_job.current_payment_id := pay_row.payment_id + 1;
                v_job.last_event_created_at := pay_row.created_at; v_job.last_event_type := 'payment'; v_job.last_event_id := pay_row.payment_id;
                v_processed := v_processed + 1;
            ELSIF trip_row.ev_type = 'maintenance' THEN
                SELECT * INTO m_row FROM vehicle_maintenances WHERE id = trip_row.ev_id;
                UPDATE vehicle_maintenances vm SET
                    vehicle_balance_before = (SELECT vehicle_balance FROM vehicles v WHERE v.vehicle_number = vm.vehicle_number)
                WHERE vm.id = m_row.id;
                UPDATE vehicles SET vehicle_balance = vehicle_balance - COALESCE(m_row.total_cost,0) WHERE vehicle_number = m_row.vehicle_number;
                UPDATE vehicle_maintenances vm SET
                    vehicle_balance_after = (SELECT vehicle_balance FROM vehicles v WHERE v.vehicle_number = vm.vehicle_number)
                WHERE vm.id = m_row.id;
                v_job.current_maintenance_id := m_row.id + 1;
                v_job.last_event_created_at := m_row.created_at; v_job.last_event_type := 'maintenance'; v_job.last_event_id := m_row.id;
                v_processed := v_processed + 1;
            END IF;
        END LOOP;

    IF NOT EXISTS (SELECT 1 FROM trips WHERE trip_id >= v_job.current_trip_id)
       AND NOT EXISTS (SELECT 1 FROM payments WHERE payment_id >= v_job.current_payment_id)
       AND NOT EXISTS (SELECT 1 FROM vehicle_maintenances WHERE id >= v_job.current_maintenance_id) THEN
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
        last_event_created_at = v_job.last_event_created_at,
        last_event_type = v_job.last_event_type,
        last_event_id = v_job.last_event_id,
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
