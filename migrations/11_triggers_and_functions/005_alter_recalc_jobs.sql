-- Idempotent column additions (safe on repeated runs)
DO $$
DECLARE
	cols TEXT[] := ARRAY[
		'customer_balance_before NUMERIC',
		'customer_balance_after NUMERIC',
		'contractor_balance_before NUMERIC',
		'contractor_balance_after NUMERIC',
		'driver_balance_before NUMERIC',
		'driver_balance_after NUMERIC',
		'vehicle_balance_before NUMERIC',
		'vehicle_balance_after NUMERIC',
		'start_trip_id INTEGER',
		'end_trip_id INTEGER',
		'start_payment_id INTEGER',
		'end_payment_id INTEGER',
		'start_maintenance_id INTEGER',
		'end_maintenance_id INTEGER',
		'current_trip_id INTEGER',
		'current_payment_id INTEGER',
		'current_maintenance_id INTEGER'
	];
	definition TEXT;
	col_name TEXT;
BEGIN
	FOREACH definition IN ARRAY cols LOOP
		col_name := split_part(definition,' ',1);
		IF NOT EXISTS (
			SELECT 1 FROM pg_attribute
			WHERE attrelid = 'public.recalc_jobs'::regclass
			  AND attname = col_name
			  AND attnum > 0 AND NOT attisdropped
		) THEN
			EXECUTE format('ALTER TABLE public.recalc_jobs ADD COLUMN %s', definition);
			RAISE NOTICE 'Added column %', col_name;
		ELSE
			RAISE NOTICE 'Column % already exists, skipping', col_name;
		END IF;
	END LOOP;
END $$;

SELECT 'recalc_jobs columns ensured' AS status;
