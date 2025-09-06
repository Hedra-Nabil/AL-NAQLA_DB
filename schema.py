import psycopg2

conn = psycopg2.connect(
    "postgresql://postgres.uafgzwkgtlthfdimraqd:Hh#1522004Nn12@aws-0-eu-west-3.pooler.supabase.com:6543/postgres"
)

cur = conn.cursor()

schema_output = []

# 🟢 1. سحب كل الجداول والأعمدة
cur.execute("""
    SELECT table_name, column_name, data_type
    FROM information_schema.columns
    WHERE table_schema = 'public'
    ORDER BY table_name, ordinal_position;
""")
tables = cur.fetchall()

current_table = None
for table, column, dtype in tables:
    if table != current_table:
        schema_output.append(f"\n-- Table: {table}")
        schema_output.append(f"CREATE TABLE {table} (")
        current_table = table
    schema_output.append(f"    {column} {dtype},")

# 🟢 2. سحب الـ functions
cur.execute("""
    SELECT routine_name, routine_definition
    FROM information_schema.routines
    WHERE specific_schema = 'public';
""")
functions = cur.fetchall()
for name, definition in functions:
    schema_output.append(f"\n-- Function: {name}")
    schema_output.append(definition if definition else "-- No definition available")

# 🟢 3. سحب الـ triggers
cur.execute("""
    SELECT tgname, tgrelid::regclass::text AS table_name, pg_get_triggerdef(oid)
    FROM pg_trigger
    WHERE NOT tgisinternal;
""")
triggers = cur.fetchall()
for name, table, definition in triggers:
    schema_output.append(f"\n-- Trigger: {name} ON {table}")
    schema_output.append(definition)

cur.close()
conn.close()

# 🟢 4. حفظ النتيجة في ملف
with open("schema.sql", "w", encoding="utf-8") as f:
    f.write("\n".join(schema_output))

print("✅ تم استخراج الـ Schema بنجاح وحفظه في schema.sql")
