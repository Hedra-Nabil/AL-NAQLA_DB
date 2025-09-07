-- ============================================
-- إصلاح balance_addition في جدول trips
-- ============================================

-- حساب balance_addition كفرق بين total_cost و contractor_cost
CREATE OR REPLACE FUNCTION apply_balance_addition() RETURNS TRIGGER AS $$
DECLARE
    v_extra_contractor_id INT;
    v_balance_addition NUMERIC(14,2);
    v_balance_before NUMERIC;
    v_balance_after NUMERIC;
BEGIN
    -- جلب contractor_id من الإعدادات
    v_extra_contractor_id := fn_get_setting_int('extra_diff_contractor_id');

    -- حساب balance_addition
    v_balance_addition := NEW.total_cost - NEW.contractor_cost;

    -- إذا كان فيه تغيير و contractor موجود، نطبق التغيير
    IF v_balance_addition <> 0 AND v_extra_contractor_id IS NOT NULL THEN
        -- جلب الرصيد الحالي
        SELECT current_balance INTO v_balance_before
        FROM contractors
        WHERE contractor_id = v_extra_contractor_id;

        -- تحديث الرصيد
        v_balance_after := v_balance_before + v_balance_addition;
        UPDATE contractors
        SET current_balance = v_balance_after,
            updated_at = NOW()
        WHERE contractor_id = v_extra_contractor_id;

        -- تسجيل في balance_history
        RAISE NOTICE 'Inserting into balance_history: contractor_id=%, transaction_type=%, reference_id=%, amount=%, balance_before=%, balance_after=%',
            v_extra_contractor_id, 'balance_addition', NEW.trip_id, v_balance_addition, v_balance_before, v_balance_after;
        INSERT INTO balance_history(
            contractor_id, transaction_type, reference_id,
            amount, balance_before, balance_after,
            description, created_at
        )
        VALUES (
            v_extra_contractor_id, 'balance_addition', NEW.trip_id,
            v_balance_addition, v_balance_before, v_balance_after,
            'Balance addition from trip ' || NEW.trip_id, NOW()
        );
    END IF;

    -- التعامل مع الحذف
    IF TG_OP = 'DELETE' THEN
        v_balance_addition := OLD.total_cost - OLD.contractor_cost;
        IF v_balance_addition <> 0 AND v_extra_contractor_id IS NOT NULL THEN
            -- جلب الرصيد الحالي
            SELECT current_balance INTO v_balance_before
            FROM contractors
            WHERE contractor_id = v_extra_contractor_id;

            -- تحديث الرصيد
            v_balance_after := v_balance_before - v_balance_addition;
            UPDATE contractors
            SET current_balance = v_balance_after,
                updated_at = NOW()
            WHERE contractor_id = v_extra_contractor_id;

            -- تسجيل في balance_history
            RAISE NOTICE 'Inserting into balance_history: contractor_id=%, transaction_type=%, reference_id=%, amount=%, balance_before=%, balance_after=%',
                v_extra_contractor_id, 'balance_deletion', OLD.trip_id, -v_balance_addition, v_balance_before, v_balance_after;
            INSERT INTO balance_history(
                contractor_id, transaction_type, reference_id,
                amount, balance_before, balance_after,
                description, created_at
            )
            VALUES (
                v_extra_contractor_id, 'balance_deletion', OLD.trip_id,
                -v_balance_addition, v_balance_before, v_balance_after,
                'Balance deletion from trip ' || OLD.trip_id, NOW()
            );
        END IF;
        RETURN OLD;
    END IF;

    RETURN NEW;
END;
$$ LANGUAGE plpgsql;

-- إنشاء الـ trigger
CREATE TRIGGER trg_apply_balance_addition
    AFTER INSERT OR UPDATE OF total_cost, contractor_cost
    ON public.trips
    FOR EACH ROW
    EXECUTE FUNCTION apply_balance_addition();
