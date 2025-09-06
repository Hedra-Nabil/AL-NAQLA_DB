-- ============================================
-- التحقق النهائي من النظام
-- ============================================

-- التحقق من وجود الدوال الأساسية
SELECT 
    routine_name,
    routine_type,
    'Function exists' as status
FROM information_schema.routines 
WHERE specific_schema = 'public' 
  AND routine_name IN (
    'log_balance_transaction',
    'fn_get_setting_int',
    'verify_and_correct_balances',
    'fn_calc_trip_costs',
    'fn_calc_total_cost',
    'fn_calc_contractor_cost',
    'fn_calc_net_trip',
    'fn_calc_maintenance_total',
    'fn_validate_vehicle',
    'fn_validate_trip_data',
    'fn_validate_payment_data',
    'recalculate_all_from_trip_batch'
  )
ORDER BY routine_name;

-- التحقق من وجود الـ triggers
SELECT 
    tgname as trigger_name,
    tgrelid::regclass as table_name,
    'Trigger exists' as status
FROM pg_trigger 
WHERE NOT tgisinternal 
  AND tgname LIKE 'trg_%'
ORDER BY tgname;

-- التحقق من وجود الفهارس
SELECT 
    indexname,
    tablename,
    'Index exists' as status
FROM pg_indexes 
WHERE schemaname = 'public' 
  AND indexname LIKE 'idx_%'
ORDER BY indexname;

-- التحقق من وجود الـ views
SELECT 
    viewname,
    'View exists' as status
FROM pg_views 
WHERE schemaname = 'public' 
  AND viewname LIKE 'v_%'
ORDER BY viewname;

-- التحقق من إعدادات النظام
SELECT 
    key,
    value,
    'Setting exists' as status
FROM app_settings 
WHERE key IN (
    'extra_diff_contractor_id',
    'company'
)
ORDER BY key;

-- تقرير نهائي
SELECT 
    'Migration completed successfully!' as message,
    NOW() as completed_at;
