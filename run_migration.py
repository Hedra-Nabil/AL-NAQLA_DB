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
    
    def run_all_migrations(self):
        migration_dirs = [
            'migrations/00_cleanup',
            'migrations/01_core_functions',
            'migrations/02_trip_triggers',
            'migrations/03_payment_triggers',
            'migrations/04_transport_triggers',
            'migrations/05_maintenance_triggers',
            'migrations/06_utility_functions',
            'migrations/07_final_setup',
            'migrations/08_fix_balance_history_constraint',
            'migrations/09_fix_balance_addition',
            'migrations/10_update_transport_costs',
            'migrations/11_triggers_and_functions'  # Added new migration directory
        ]
        
        print('Starting all migrations...')
        print('=' * 50)
        
        success_count = 0
        
        for migration_dir in migration_dirs:
            if self.run_migration(migration_dir):
                success_count += 1
                print('Success')
            else:
                print('Failed')
                break
            print('-' * 30)
        
        print('=' * 50)
        print(f'Final result: {success_count}/{len(migration_dirs)} migrations succeeded')
        
        if success_count == len(migration_dirs):
            print('All migrations completed successfully!')
        else:
            print('Some migrations failed!')
        
        return success_count == len(migration_dirs)

def main():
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
