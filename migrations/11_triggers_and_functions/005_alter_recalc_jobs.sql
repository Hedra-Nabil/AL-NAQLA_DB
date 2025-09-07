-- ============================================
-- Alter recalc_jobs table to add necessary columns
-- ============================================

-- Add columns to track recalculation progress
ALTER TABLE recalc_jobs
ADD COLUMN customer_balance_before NUMERIC,
ADD COLUMN customer_balance_after NUMERIC,
ADD COLUMN contractor_balance_before NUMERIC,
ADD COLUMN contractor_balance_after NUMERIC,
ADD COLUMN driver_balance_before NUMERIC,
ADD COLUMN driver_balance_after NUMERIC,
ADD COLUMN vehicle_balance_before NUMERIC,
ADD COLUMN vehicle_balance_after NUMERIC,
ADD COLUMN start_trip_id INTEGER,
ADD COLUMN end_trip_id INTEGER,
ADD COLUMN start_payment_id INTEGER,
ADD COLUMN end_payment_id INTEGER,
ADD COLUMN start_maintenance_id INTEGER,
ADD COLUMN end_maintenance_id INTEGER,
ADD COLUMN current_trip_id INTEGER,
ADD COLUMN current_payment_id INTEGER,
ADD COLUMN current_maintenance_id INTEGER;
