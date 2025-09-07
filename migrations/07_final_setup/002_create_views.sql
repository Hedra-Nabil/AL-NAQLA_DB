-- ============================================
-- إنشاء الـ Views للتقارير
-- ============================================

-- View لتقرير أرصدة العملاء
CREATE OR REPLACE VIEW v_customer_balance_summary AS
SELECT 
    c.customer_id,
    c.customer_name,
    c.current_balance,
    COUNT(t.trip_id) as total_trips,
    SUM(t.total_cost) as total_spent,
    MAX(t.trip_date) as last_trip_date
FROM customers c
LEFT JOIN trips t ON c.customer_id = t.customer_id
GROUP BY c.customer_id, c.customer_name, c.current_balance;

-- View لتقرير أرصدة السائقين
CREATE OR REPLACE VIEW v_driver_balance_summary AS
SELECT 
    d.driver_id,
    d.driver_name,
    d.current_balance,
    COUNT(t.trip_id) as total_trips,
    SUM(t.driver_fare) as total_earned,
    MAX(t.trip_date) as last_trip_date
FROM drivers d
LEFT JOIN trips t ON d.driver_id = t.driver_id
GROUP BY d.driver_id, d.driver_name, d.current_balance;

-- View لتقرير أرصدة المقاولين
CREATE OR REPLACE VIEW v_contractor_balance_summary AS
SELECT 
    c.contractor_id,
    c.contractor_name,
    c.current_balance,
    COUNT(t.trip_id) as total_trips,
    SUM(t.contractor_cost) as total_earned,
    MAX(t.trip_date) as last_trip_date
FROM contractors c
LEFT JOIN trips t ON c.contractor_id = t.contractor_id
GROUP BY c.contractor_id, c.contractor_name, c.current_balance;

-- View لتقرير أرصدة المركبات
CREATE OR REPLACE VIEW v_vehicle_balance_summary AS
SELECT 
    v.vehicle_number,
    v.vehicle_type,
    v.vehicle_balance,
    COUNT(t.trip_id) as total_trips,
    SUM(t.net_trip) as total_earned,
    MAX(t.trip_date) as last_trip_date
FROM vehicles v
LEFT JOIN trips t ON v.vehicle_number = t.vehicle_number
GROUP BY v.vehicle_number, v.vehicle_type, v.vehicle_balance;

-- View لتقرير شامل لجميع الأرصدة
CREATE OR REPLACE VIEW v_all_balances AS
SELECT 
    'customer' as entity_type,
    customer_id::TEXT as entity_id,
    customer_name as entity_name,
    current_balance as balance,
    'customers' as table_name
FROM customers
UNION ALL
SELECT 
    'driver' as entity_type,
    driver_id::TEXT as entity_id,
    driver_name as entity_name,
    current_balance as balance,
    'drivers' as table_name
FROM drivers
UNION ALL
SELECT 
    'contractor' as entity_type,
    contractor_id::TEXT as entity_id,
    contractor_name as entity_name,
    current_balance as balance,
    'contractors' as table_name
FROM contractors
UNION ALL
SELECT 
    'vehicle' as entity_type,
    vehicle_number as entity_id,
    vehicle_number as entity_name,
    vehicle_balance as balance,
    'vehicles' as table_name
FROM vehicles;
