-- ============================================
-- دوال التنظيف والصيانة
-- ============================================

-- 1. دالة تنظيف البيانات القديمة
CREATE OR REPLACE FUNCTION cleanup_old_data(p_days_old INTEGER DEFAULT 365) 
RETURNS TABLE(table_name TEXT, deleted_count INTEGER) AS run_migration.py
DECLARE
    v_cutoff_date DATE;
    v_count INTEGER;
BEGIN
    v_cutoff_date := CURRENT_DATE - INTERVAL '1 day' * p_days_old;
    
    -- تنظيف balance_history القديم
    DELETE FROM balance_history 
    WHERE created_at < v_cutoff_date;
    GET DIAGNOSTICS v_count = ROW_COUNT;
    RETURN QUERY SELECT 'balance_history'::TEXT, v_count;
    
    -- تنظيف vehicle_balance_history القديم
    DELETE FROM vehicle_balance_history 
    WHERE created_at < v_cutoff_date;
    GET DIAGNOSTICS v_count = ROW_COUNT;
    RETURN QUERY SELECT 'vehicle_balance_history'::TEXT, v_count;
    
    -- تنظيف company_ledger القديم
    DELETE FROM company_ledger 
    WHERE created_at < v_cutoff_date;
    GET DIAGNOSTICS v_count = ROW_COUNT;
    RETURN QUERY SELECT 'company_ledger'::TEXT, v_count;
    
END;
run_migration.py LANGUAGE plpgsql;

-- 2. دالة إعادة بناء الفهارس
CREATE OR REPLACE FUNCTION rebuild_indexes() RETURNS TEXT AS run_migration.py
DECLARE
    r RECORD;
    v_result TEXT := '';
BEGIN
    -- إعادة بناء فهارس الجداول الرئيسية
    FOR r IN 
        SELECT schemaname, tablename 
        FROM pg_tables 
        WHERE schemaname = 'public' 
        AND tablename IN ('trips', 'payments', 'balance_history', 'transport_costs', 'vehicle_maintenances')
    LOOP
        EXECUTE 'REINDEX TABLE ' || r.schemaname || '.' || r.tablename;
        v_result := v_result || 'Rebuilt index for ' || r.tablename || E'\n';
    END LOOP;
    
    RETURN v_result;
END;
run_migration.py LANGUAGE plpgsql;

-- 3. دالة تحديث الإحصائيات
CREATE OR REPLACE FUNCTION update_statistics() RETURNS TEXT AS run_migration.py
DECLARE
    r RECORD;
    v_result TEXT := '';
BEGIN
    -- تحديث إحصائيات الجداول الرئيسية
    FOR r IN 
        SELECT schemaname, tablename 
        FROM pg_tables 
        WHERE schemaname = 'public' 
        AND tablename IN ('trips', 'payments', 'balance_history', 'transport_costs', 'vehicle_maintenances')
    LOOP
        EXECUTE 'ANALYZE ' || r.schemaname || '.' || r.tablename;
        v_result := v_result || 'Updated statistics for ' || r.tablename || E'\n';
    END LOOP;
    
    RETURN v_result;
END;
run_migration.py LANGUAGE plpgsql;