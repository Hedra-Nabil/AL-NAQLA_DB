-- ============================================
-- الإعداد النهائي للنظام
-- ============================================

-- إنشاء الفهارس لتحسين الأداء
CREATE INDEX IF NOT EXISTS idx_trips_customer_id ON trips(customer_id);
CREATE INDEX IF NOT EXISTS idx_trips_driver_id ON trips(driver_id);
CREATE INDEX IF NOT EXISTS idx_trips_contractor_id ON trips(contractor_id);
CREATE INDEX IF NOT EXISTS idx_trips_vehicle_number ON trips(vehicle_number);
CREATE INDEX IF NOT EXISTS idx_trips_trip_date ON trips(trip_date);

CREATE INDEX IF NOT EXISTS idx_payments_customer_id ON payments(customer_id);
CREATE INDEX IF NOT EXISTS idx_payments_driver_id ON payments(driver_id);
CREATE INDEX IF NOT EXISTS idx_payments_contractor_id ON payments(contractor_id);

CREATE INDEX IF NOT EXISTS idx_balance_history_entity ON balance_history(entity_type, entity_id);
CREATE INDEX IF NOT EXISTS idx_balance_history_reference ON balance_history(reference_id);
CREATE INDEX IF NOT EXISTS idx_balance_history_created_at ON balance_history(created_at);

-- إنشاء الـ views للتقارير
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
