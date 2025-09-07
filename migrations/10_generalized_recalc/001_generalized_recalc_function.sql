-- ============================================
-- Generalized Recalculation Function
-- ============================================

-- Add columns to recalc_jobs for generalized processing
ALTER TABLE recalc_jobs
ADD COLUMN entity_type TEXT NOT NULL, -- Type of entity (e.g., trip, payment)
ADD COLUMN operation_type TEXT NOT NULL DEFAULT 'recalculation', -- Type of operation
ADD COLUMN last_processed_id INTEGER; -- Last processed record ID

-- Generalized batch processing function
CREATE OR REPLACE FUNCTION process_entity_batch(
    p_entity_type TEXT,
    p_last_id INTEGER,
    p_limit INTEGER
) RETURNS TABLE(updated_count INTEGER, last_id INTEGER) AS $$
DECLARE
    v_table_name TEXT;
    v_updated_count INTEGER := 0;
    v_last_id INTEGER := p_last_id;
BEGIN
    -- Determine the table name based on entity type
    CASE p_entity_type
        WHEN 'trip' THEN v_table_name := 'trips';
        WHEN 'payment' THEN v_table_name := 'payments';
        ELSE
            RAISE EXCEPTION 'Unsupported entity type: %', p_entity_type;
    END CASE;

    -- Process records in batches
    FOR record IN
        EXECUTE format(
            'SELECT id FROM %I WHERE id > $1 ORDER BY id LIMIT $2',
            v_table_name
        )
        USING p_last_id, p_limit
    LOOP
        -- Perform logic for each record
        PERFORM process_record(p_entity_type, record.id);

        -- Update progress
        v_updated_count := v_updated_count + 1;
        v_last_id := record.id;
    END LOOP;

    RETURN QUERY SELECT v_updated_count, v_last_id;
END;
$$ LANGUAGE plpgsql;
