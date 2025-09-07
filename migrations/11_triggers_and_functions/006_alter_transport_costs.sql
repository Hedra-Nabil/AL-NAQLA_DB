-- ============================================
-- Alter transport_costs table to add contractor_id
-- ============================================

ALTER TABLE transport_costs
ADD COLUMN contractor_id INTEGER;
