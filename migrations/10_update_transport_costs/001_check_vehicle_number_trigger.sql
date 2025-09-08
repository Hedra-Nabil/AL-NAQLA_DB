-- التريجر والفانكشن للتحقق من vehicle_number (idempotent)

CREATE OR REPLACE FUNCTION check_vehicle_number() RETURNS TRIGGER AS $$
BEGIN
    -- التحقق من وجود vehicle_number في جدول vehicles
    IF NOT EXISTS (
        SELECT 1 FROM vehicles WHERE vehicle_number = NEW.vehicle_number
    ) THEN
        -- إذا لم تكن القيمة موجودة، تعيين NULL
        NEW.vehicle_number := NULL;
    END IF;
    RETURN NEW;
END;
$$ LANGUAGE plpgsql;

-- إسقاط التريجر أولاً لو موجود ثم إعادة إنشائه لضمان تكرار آمن
DO $$
BEGIN
    IF EXISTS (
        SELECT 1 FROM pg_trigger
        WHERE tgname = 'trg_check_vehicle_number'
          AND tgrelid = 'public.transport_costs'::regclass
    ) THEN
        EXECUTE 'DROP TRIGGER trg_check_vehicle_number ON public.transport_costs';
    END IF;
    EXECUTE 'CREATE TRIGGER trg_check_vehicle_number BEFORE INSERT OR UPDATE ON public.transport_costs FOR EACH ROW EXECUTE FUNCTION check_vehicle_number()';
END $$;

SELECT 'Trigger trg_check_vehicle_number ensured (created or replaced)' AS status;
