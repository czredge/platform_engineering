"""Open DuckDB with S3 access to the lab's object storage."""
import glob, json, os, duckdb

def connect():
    con = duckdb.connect()
    con.execute("SET TimeZone = 'UTC'")   # dates and partitions in UTC, not the machine's local time
    ext = glob.glob(os.path.join(os.path.dirname(duckdb.__file__), "..", "duckdb_extension_httpfs", "extensions", "*", "httpfs.duckdb_extension"))
    con.execute(f"LOAD '{ext[0]}'") if ext else con.execute("LOAD httpfs")
    con.execute(f"""CREATE SECRET lake (TYPE s3, KEY_ID '{os.environ["S3_KEY"]}', SECRET '{os.environ["S3_SECRET"]}',
                    ENDPOINT '{os.environ.get("S3_ENDPOINT", "192.0.2.2:8333")}', URL_STYLE 'path', USE_SSL false)""")
    return con
