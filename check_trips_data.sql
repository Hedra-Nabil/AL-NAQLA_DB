-- التحقق من البيانات في جدول trips
SELECT trip_id, customer_id, balance_addition, balance_addition_before, balance_addition_after
FROM public.trips
WHERE balance_addition IS NOT NULL;
