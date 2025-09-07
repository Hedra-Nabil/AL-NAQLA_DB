-- التحقق من التريجرات المفعّلة على جدول trips
SELECT event_object_table AS table_name,
       trigger_name,
       action_timing,
       event_manipulation
FROM information_schema.triggers
WHERE event_object_table = 'trips';
