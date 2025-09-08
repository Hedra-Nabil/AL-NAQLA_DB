-- ============================================
-- Alter transport_costs table to add contractor_id (idempotent)
-- ============================================
DO $$
BEGIN
	IF NOT EXISTS (
		SELECT 1 FROM pg_attribute
		WHERE attrelid = 'public.transport_costs'::regclass
		  AND attname = 'contractor_id'
		  AND attnum > 0 AND NOT attisdropped
	) THEN
		ALTER TABLE public.transport_costs ADD COLUMN contractor_id INTEGER;
		RAISE NOTICE 'Added contractor_id to transport_costs';
	ELSE
		RAISE NOTICE 'contractor_id already exists on transport_costs, skipping';
	END IF;
END $$;

SELECT 'transport_costs.contractor_id ensured' AS status;
