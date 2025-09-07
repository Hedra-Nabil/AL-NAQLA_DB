-- ============================================
-- حذف جميع الـ Triggers الموجودة
-- ============================================

-- حذف triggers الرحلات
DROP TRIGGER IF EXISTS trg_apply_balance_addition ON trips;
DROP TRIGGER IF EXISTS trg_compute_contractor_cost ON trips;
DROP TRIGGER IF EXISTS trg_compute_net_trip_company_only ON trips;
DROP TRIGGER IF EXISTS trg_compute_net_trip ON trips;
DROP TRIGGER IF EXISTS trg_compute_total_cost ON trips;
DROP TRIGGER IF EXISTS trg_smart_balance_snapshot ON trips;
DROP TRIGGER IF EXISTS trg_sync_contractor_balance_on_cost ON trips;
DROP TRIGGER IF EXISTS trg_sync_contractor_extra_diff ON trips;
DROP TRIGGER IF EXISTS trg_sync_extra_diff_contractor ON trips;
DROP TRIGGER IF EXISTS trg_sync_customer_balance_on_total ON trips;
DROP TRIGGER IF EXISTS trg_sync_driver_balance_on_fare ON trips;
DROP TRIGGER IF EXISTS trg_sync_driver_cost_from_trip ON trips;
DROP TRIGGER IF EXISTS trg_validate_vehicle ON trips;
DROP TRIGGER IF EXISTS trg_validate_trip_data ON trips;
DROP TRIGGER IF EXISTS trg_sync_customer_balance ON trips;
DROP TRIGGER IF EXISTS trg_sync_driver_balance ON trips;
DROP TRIGGER IF EXISTS trg_sync_contractor_balance ON trips;
DROP TRIGGER IF EXISTS trg_sync_vehicle_balance ON trips;
DROP TRIGGER IF EXISTS trg_z_snap_contractor_on_cost ON trips;
DROP TRIGGER IF EXISTS trg_z_snap_customer_on_total ON trips;
DROP TRIGGER IF EXISTS trg_z_snap_driver_on_fare ON trips;
DROP TRIGGER IF EXISTS trg_z_snap_on_advance_payment ON trips;
DROP TRIGGER IF EXISTS trg_z_snap_vehicle_on_net ON trips;

-- حذف triggers المدفوعات
DROP TRIGGER IF EXISTS trg_apply_payments_to_balances ON payments;
DROP TRIGGER IF EXISTS trg_snap_payment_balances ON payments;
DROP TRIGGER IF EXISTS trg_apply_payment_balances ON payments;

DROP TRIGGER IF EXISTS trg_handle_scale_cost ON transport_costs;
DROP TRIGGER IF EXISTS trg_sync_driver_fare_from_cost ON transport_costs;
DROP TRIGGER IF EXISTS trg_sync_trip_advance_from_costs ON transport_costs;
DROP TRIGGER IF EXISTS trg_update_trip_costs_from_transport ON transport_costs;

-- حذف triggers الصيانة
DROP TRIGGER IF EXISTS trg_compute_maintenance_total ON vehicle_maintenances;
DROP TRIGGER IF EXISTS trg_snap_vehicle_maintenance_balances ON vehicle_maintenances;
DROP TRIGGER IF EXISTS trg_sync_vehicle_balance_on_maintenance ON vehicle_maintenances;

-- رسالة نجاح العملية
SELECT 'All triggers dropped successfully' AS status;