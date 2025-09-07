-- ============================================
-- إصلاح CHECK constraint لـ transaction_type في balance_history
-- ============================================

-- إزالة الـ CHECK constraint إذا كان موجوداً
ALTER TABLE balance_history DROP CONSTRAINT IF EXISTS balance_history_transaction_type_check;

-- إضافة CHECK constraint جديد يسمح بجميع القيم المستخدمة
ALTER TABLE balance_history ADD CONSTRAINT balance_history_transaction_type_check
CHECK (transaction_type IN (
    'trip',
    'driver_fare',
    'contractor_cost',
    'net_trip',
    'payment',
    'driver_payment',
    'contractor_payment',
    'maintenance',
    'scale',
    'extra_diff',
    'recalculation',
    'total_balance_addition'
));
