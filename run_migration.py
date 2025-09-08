import psycopg2
from pathlib import Path

class MigrationManager:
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
            
    def execute_sql_file(self, file_path):
        try:
            with open(file_path, 'r', encoding='utf-8-sig') as f:
                sql = f.read()
            # Normalize escaped dollar-quoting from \$\$ to $$ (files may have been escaped)
            sql = sql.replace('\\$\\$', '$$')
            print(f'Executing: {file_path}')
            self.cur.execute(sql)
            self.conn.commit()
            print(f'Success: {file_path}')
            return True
            
        except Exception as e:
            print(f'Error in {file_path}: {e}')
            self.conn.rollback()
            return False
    
    def run_migration(self, migration_dir):
        migration_path = Path(migration_dir)
        
        if not migration_path.exists():
            print(f'Directory not found: {migration_dir}')
            return False
            
        sql_files = sorted(migration_path.glob('*.sql'))
        
        print(f'Starting migration: {migration_dir}')
        print(f'Number of files: {len(sql_files)}')
        
        success_count = 0
        
        for sql_file in sql_files:
            if self.execute_sql_file(sql_file):
                success_count += 1
            else:
                print('Migration stopped due to error')
                break
                
        print(f'Result: {success_count}/{len(sql_files)} files succeeded')
        return success_count == len(sql_files)
    
    def run_all_migrations(self, root_dir: str = 'migrations'):
        """تشغيل كل المجلدات الموجودة فعلياً داخل مجلد الميجريشن بالترتيب.

        المنطق:
        - نجمع كل المجلدات الفرعية داخل `migrations/` (مثل 00_cleanup, 11_triggers_and_functions ...)
        - نرتبها أبجدياً (الأرقام في البداية تضمن الترتيب الزمني)
        - نتجاهل أي أسماء غير مجلدات
        - لا نفشل بسبب مجلد غير موجود (كان في القائمة القديمة)
        """
        root_path = Path(root_dir)
        if not root_path.exists():
            print(f'Root migrations directory not found: {root_dir}')
            return False

        # اكتشاف المجلدات الفعلية فقط
        detected_dirs = [p for p in root_path.iterdir() if p.is_dir()]
        detected_dirs.sort(key=lambda p: p.name)

        if not detected_dirs:
            print('No migration sub-directories found.')
            return False

        print('Starting all migrations (auto-detected)...')
        print('=' * 60)
        print('Detected order:')
        for d in detected_dirs:
            print(f'  - {d.name}')
        print('=' * 60)

        success_dirs = 0
        for d in detected_dirs:
            if self.run_migration(str(d)):
                success_dirs += 1
                print(f'[OK] {d.name}')
            else:
                print(f'[FAIL] {d.name} (stopping)')
                break
            print('-' * 40)

        print('=' * 60)
        print(f'Final result: {success_dirs}/{len(detected_dirs)} directories succeeded')
        all_ok = success_dirs == len(detected_dirs)
        print('All migrations completed successfully!' if all_ok else 'Some migrations failed!')
        return all_ok

def main():
    # يُفضل مستقبلاً أخذ الـ URL من متغير بيئة بدل تركه هكذا في الكود.
    DB_URL = 'postgresql://postgres.uafgzwkgtlthfdimraqd:Hh#1522004Nn12@aws-0-eu-west-3.pooler.supabase.com:6543/postgres'

    migrator = MigrationManager(DB_URL)

    try:
        if not migrator.connect():
            return

        migrator.run_all_migrations()

    except Exception as e:
        print(f'General error: {e}')
    finally:
        migrator.disconnect()

if __name__ == '__main__':
    main()
