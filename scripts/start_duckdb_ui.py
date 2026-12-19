import duckdb
from pathlib import Path

# Locate the project database
PROJECT_ROOT = Path(__file__).resolve().parent.parent
DB_PATH = PROJECT_ROOT / "ecom_sales.duckdb"

# Connect to DuckDB
con = duckdb.connect(str(DB_PATH))

try:
    # Start the browser interface
    con.execute("CALL start_ui();")

    print("DuckDB UI started.")
    print("Keep this terminal open.")
    input("Press Enter to close DuckDB UI...")

finally:
    con.close()