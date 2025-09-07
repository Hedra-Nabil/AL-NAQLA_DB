-- ============================================
-- إعادة حساب جميع الأرصدة والـ Snapshots
-- بعد التحديثات الجديدة في النظام
-- ============================================

BEGIN;

-- Lightweight wrapper invoking the new recalculation engine (run_recalc_loop)
-- Removes obsolete direct balance rewrite logic to prevent conflicts with new triggers.
DO $$
DECLARE v_status TEXT; BEGIN
    -- Ensure at least one pending job exists; if not create generic job
    IF NOT EXISTS (SELECT 1 FROM recalc_jobs WHERE status IN ('pending','in_progress')) THEN
        INSERT INTO recalc_jobs (status, created_at) VALUES ('pending', NOW());
    END IF;
    -- Run loop (batch size 30, max 200 loops)
    SELECT run_recalc_loop(NULL, 30, 200) INTO v_status;
    RAISE NOTICE 'Recalc finished with status: %', v_status;
END $$;

-- رسالة تأكيد إعادة الحساب
SELECT 'تم إعادة حساب جميع الأرصدة والـ Snapshots و balance_addition بنجاح' AS status;

COMMIT;
