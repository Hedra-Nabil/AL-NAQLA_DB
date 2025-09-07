import psycopg2
from pathlib import Path
import psycopg2

class BalanceRecalculator:
    def __init__(self, db_url):
        self.db_url = db_url
        self.conn = None
        self.cur = None

    def connect(self):
        try:
            self.conn = psycopg2.connect(self.db_url)
            self.cur = self.conn.cursor()
            print('Connected to database successfully')
            return True
        except Exception as e:
            print(f'Failed to connect: {e}')
            return False

    def disconnect(self):
        if self.cur:
            self.cur.close()
        if self.conn:
            self.conn.close()
        print('Disconnected from database')

    def create_backup(self):
        """إنشاء نسخة احتياطية سريعة من الأرصدة الحالية"""
        try:
            print('💾 إنشاء نسخة احتياطية من الأرصدة الحالية...')

            # نسخ أرصدة العملاء
            self.cur.execute("""
                CREATE TEMP TABLE customers_backup AS
                SELECT customer_id, current_balance FROM customers
            """)

            # نسخ أرصدة السائقين
            self.cur.execute("""
                CREATE TEMP TABLE drivers_backup AS
                SELECT driver_id, current_balance FROM drivers
            """)

            # نسخ أرصدة المقاولين
            self.cur.execute("""
                CREATE TEMP TABLE contractors_backup AS
                SELECT contractor_id, current_balance FROM contractors
            """)

            # نسخ أرصدة المركبات
            self.cur.execute("""
                CREATE TEMP TABLE vehicles_backup AS
                SELECT vehicle_number, vehicle_balance FROM vehicles
            """)

            print('✅ تم إنشاء النسخة الاحتياطية')
            return True

        except Exception as e:
            print(f'❌ فشل في إنشاء النسخة الاحتياطية: {e}')
            return False

    def execute_sql_file(self, file_path):
        try:
            with open(file_path, 'r', encoding='utf-8-sig') as f:
                sql = f.read()

            print(f'Executing balance recalculation script: {file_path}')

            # تنفيذ SQL كاملاً
            self.cur.execute(sql)
            self.conn.commit()
            print('Balance recalculation completed successfully')
            return True

        except Exception as e:
            print(f'Error in balance recalculation: {e}')
            self.conn.rollback()
            return False

    def recalculate_balances(self):
        script_path = Path('recalculate_balances.sql')

        if not script_path.exists():
            print(f'❌ خطأ: ملف الـ script غير موجود: {script_path}')
            print('تأكد من وجود ملف recalculate_balances.sql في نفس المجلد')
            return False

        # عرض معلومات الملف
        file_size = script_path.stat().st_size
        print(f'📄 حجم ملف الـ script: {file_size:,} bytes')
        print('🔄 بدء إعادة حساب الأرصدة...')

        # إنشاء نسخة احتياطية
        if not self.create_backup():
            print('⚠️  تحذير: فشل في إنشاء النسخة الاحتياطية، لكن سيتم المتابعة')

        print('⚠️  تحذير: هذه العملية قد تستغرق وقتاً طويلاً حسب حجم البيانات')
        print('=' * 60)

        success = self.execute_sql_file(script_path)

        print('=' * 60)
        if success:
            print('✅ تم إعادة حساب جميع الأرصدة بنجاح!')
            print('📊 تم تحديث:')
            print('   • أرصدة العملاء')
            print('   • أرصدة السائقين')
            print('   • أرصدة المقاولين')
            print('   • أرصدة المركبات')
            print('   • balance_addition للرحلات')
            print('   • جميع الـ snapshots في الجداول')

            # عرض إحصائيات سريعة
            try:
                self.cur.execute("""
                    SELECT
                        (SELECT COUNT(*) FROM customers WHERE current_balance != 0) as customers_with_balance,
                        (SELECT COUNT(*) FROM drivers WHERE current_balance != 0) as drivers_with_balance,
                        (SELECT COUNT(*) FROM contractors WHERE current_balance != 0) as contractors_with_balance,
                        (SELECT COUNT(*) FROM vehicles WHERE vehicle_balance != 0) as vehicles_with_balance,
                        (SELECT COUNT(*) FROM trips WHERE balance_addition != 0) as trips_with_addition
                """)
                stats = self.cur.fetchone()
                print('📈 إحصائيات سريعة:')
                print(f'   • عملاء لديهم رصيد: {stats[0]}')
                print(f'   • سائقين لديهم رصيد: {stats[1]}')
                print(f'   • مقاولين لديهم رصيد: {stats[2]}')
                print(f'   • مركبات لديها رصيد: {stats[3]}')
                print(f'   • رحلات لديها balance_addition: {stats[4]}')
            except Exception as e:
                print(f'⚠️  تعذر عرض الإحصائيات: {e}')
        else:
            print(f'❌ فشل في إعادة حساب الأرصدة!')
            print('تحقق من رسائل الخطأ أعلاه')

            # محاولة استعادة النسخة الاحتياطية
            print('🔄 محاولة استعادة النسخة الاحتياطية...')
            try:
                self.cur.execute("""
                    UPDATE customers SET current_balance = b.current_balance
                    FROM customers_backup b WHERE customers.customer_id = b.customer_id;
                    UPDATE drivers SET current_balance = b.current_balance
                    FROM drivers_backup b WHERE drivers.driver_id = b.driver_id;
                    UPDATE contractors SET current_balance = b.current_balance
                    FROM contractors_backup b WHERE contractors.contractor_id = b.contractor_id;
                    UPDATE vehicles SET vehicle_balance = b.vehicle_balance
                    FROM vehicles_backup b WHERE vehicles.vehicle_number = b.vehicle_number;
                """)
                self.conn.commit()
                print('✅ تم استعادة النسخة الاحتياطية')
            except Exception as restore_error:
                print(f'❌ فشل في استعادة النسخة الاحتياطية: {restore_error}')

        return success

def main():
    # نفس URL قاعدة البيانات من run_migration.py
    DB_URL = 'postgresql://postgres.uafgzwkgtlthfdimraqd:Hh#1522004Nn12@aws-0-eu-west-3.pooler.supabase.com:6543/postgres'

    recalculator = BalanceRecalculator(DB_URL)

    try:
        if not recalculator.connect():
            return

        recalculator.recalculate_balances()

    except Exception as e:
        print(f'General error: {e}')
    finally:
        recalculator.disconnect()

if __name__ == '__main__':
    main()
