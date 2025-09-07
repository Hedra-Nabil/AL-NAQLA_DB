-- التريجر والفانكشن للتحقق من vehicle_number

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

-- إنشاء التريجر
CREATE TRIGGER trg_check_vehicle_number
BEFORE INSERT OR UPDATE ON transport_costs
FOR EACH ROW
EXECUTE FUNCTION check_vehicle_number();
