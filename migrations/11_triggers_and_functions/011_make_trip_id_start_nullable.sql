-- ============================================
-- Fix: allow NULL in recalc_jobs.trip_id_start
-- سبب الخطأ: تريجر log_recalc_job يُدرج صف عند تحديث/حذف payments أو vehicle_maintenances
-- بدون تحديد recalc_start_trip_id فيصبح NULL ويصطدم بقيد NOT NULL على trip_id_start
-- الحل: جعل العمود يقبل NULL (المحرك يستخدم الأعمدة current_* فقط بشكل شرطي)
-- Idempotent: التعديل يمكن تنفيذه عدة مرات بلا ضرر
DO $$
BEGIN
    IF EXISTS (
        SELECT 1 FROM information_schema.columns
        WHERE table_schema='public' AND table_name='recalc_jobs' AND column_name='trip_id_start'
    ) THEN
        -- إسقاط NOT NULL لو موجود
        BEGIN
            ALTER TABLE public.recalc_jobs ALTER COLUMN trip_id_start DROP NOT NULL;
        EXCEPTION WHEN others THEN
            -- تجاهل (ربما سقط القيد مسبقاً)
            NULL;
        END;
    END IF;
END $$;

-- (اختياري) ضبط أي قيم NULL قد تحتاج مرجع لاحق: لا نلمسها الآن
SELECT 'trip_id_start now nullable' AS status;
