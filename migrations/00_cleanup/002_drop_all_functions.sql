-- ============================================
-- حذف جميع الـ Functions الموجودة
-- ============================================

-- حذف functions الأساسية
DROP FUNCTION IF EXISTS trg_sync_driver_cost_from_trip();
DROP FUNCTION IF EXISTS trg_sync_driver_fare_from_cost();
DROP FUNCTION IF EXISTS trg_compute_net_trip_company_only();
DROP FUNCTION IF EXISTS trg_sync_contractor_extra_diff();
DROP FUNCTION IF EXISTS trg_sync_customer_balance_on_total();
DROP FUNCTION IF EXISTS update_subsequent_trips_manual(integer, date);
DROP FUNCTION IF EXISTS trg_compute_maintenance_total();
DROP FUNCTION IF EXISTS verify_and_correct_balances(integer);
DROP FUNCTION IF EXISTS trg_sync_vehicle_balance_on_maintenance();
DROP FUNCTION IF EXISTS fn_get_setting_int(text);
DROP FUNCTION IF EXISTS fn_calc_trip_costs(integer);
DROP FUNCTION IF EXISTS trg_validate_vehicle();
DROP FUNCTION IF EXISTS apply_balance_addition();
DROP FUNCTION IF EXISTS trg_smart_balance_snapshot();
DROP FUNCTION IF EXISTS recalc_customer_trips_batch(integer, date, integer, integer);
DROP FUNCTION IF EXISTS trg_update_trip_costs_from_transport();
DROP FUNCTION IF EXISTS trg_compute_total_cost();
DROP FUNCTION IF EXISTS trg_compute_contractor_cost();
DROP FUNCTION IF EXISTS trg_sync_trip_advance_from_costs();
DROP FUNCTION IF EXISTS trg_snap_vehicle_maintenance_balances();
DROP FUNCTION IF EXISTS trg_snap_customer_on_total();
DROP FUNCTION IF EXISTS trg_snap_driver_on_fare();
DROP FUNCTION IF EXISTS trg_snap_contractor_on_cost();
DROP FUNCTION IF EXISTS trg_snap_vehicle_on_net();
DROP FUNCTION IF EXISTS trg_snap_on_advance_payment();
DROP FUNCTION IF EXISTS trg_snap_payment_balances();
DROP FUNCTION IF EXISTS recalc_driver_trips_batch(integer, date, integer, integer);
DROP FUNCTION IF EXISTS recalc_contractor_trips_batch(integer, date, integer, integer);
DROP FUNCTION IF EXISTS recalc_vehicle_trips_batch(text, date, integer, integer);
DROP FUNCTION IF EXISTS log_balance_transaction(text, text, text, numeric, integer, integer, integer, text, integer, text);
DROP FUNCTION IF EXISTS apply_total_balance_addition();
DROP FUNCTION IF EXISTS trg_handle_scale_cost();
DROP FUNCTION IF EXISTS trg_sync_driver_balance_on_fare();
DROP FUNCTION IF EXISTS trg_sync_contractor_balance_on_cost();
DROP FUNCTION IF EXISTS trg_apply_payments_to_balances();

-- رسالة نجاح العملية
SELECT 'All functions dropped successfully' AS status;