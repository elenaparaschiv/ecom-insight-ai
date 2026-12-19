import duckdb
from pathlib import Path

# Locate the database relative to the project
PROJECT_ROOT = Path(__file__).resolve().parent.parent
DB_PATH = PROJECT_ROOT / "ecom_sales.duckdb"

# Connect in read-only mode
con = duckdb.connect(str(DB_PATH), read_only=True)

print("\n=== DATABASE TABLES ===")
con.sql("SHOW ALL TABLES").show()

print("\n=== TABLE STRUCTURE: ORDERS ===")
con.sql("DESCRIBE raw.orders").show()

print("\n=== SAMPLE ORDERS ===")
con.sql("SELECT * FROM raw.orders LIMIT 10").show()

print("\n=== ROW COUNTS ===")
con.sql("""
    SELECT 'customers' AS table_name, COUNT(*) AS rows
    FROM raw.customers

    UNION ALL

    SELECT 'orders', COUNT(*)
    FROM raw.orders

    UNION ALL

    SELECT 'order_items', COUNT(*)
    FROM raw.order_items

    UNION ALL

    SELECT 'returns', COUNT(*)
    FROM raw.returns
""").show()

con.close()