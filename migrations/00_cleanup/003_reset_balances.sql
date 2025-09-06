-- ============================================
-- تصفير جميع الأرصدة
-- ============================================

-- تصفير أرصدة الجداول الرئيسية
UPDATE customers SET current_balance = 0, updated_at = NOW();
UPDATE drivers SET current_balance = 0, updated_at = NOW();
UPDATE contractors SET current_balance = 0, updated_at = NOW();
UPDATE vehicles SET vehicle_balance = 0, updated_at = NOW();

-- تصفير أرصدة الرحلات
UPDATE trips SET 
    customer_balance_before = 0,
    customer_balance_after = 0,
    driver_balance_before = 0,
    driver_balance_after = 0,
    contractor_balance_before = 0,
    contractor_balance_after = 0,
    vehicle_balance_before = 0,
    vehicle_balance_after = 0,
    balance_addition_before = 0,
    balance_addition_after = 0,
    updated_at = NOW();

-- تصفير أرصدة الصيانة
UPDATE vehicle_maintenances SET 
    vehicle_balance_before = 0,
    vehicle_balance_after = 0,
    updated_at = NOW();

-- تصفير أرصدة المدفوعات
UPDATE payments SET 
    customer_balance_before = 0,
    customer_balance_after = 0,
    contractor_balance_before = 0,
    contractor_balance_after = 0,
    driver_balance_before = 0,
    driver_balance_after = 0,
    updated_at = NOW();

-- رسالة نجاح العملية
SELECT 'All balances reset successfully' AS status;