"""Run one SQL statement in DuckDB (with lake access) and print the result."""
import sys, time
from lakeconf import connect
con = connect()
t = time.time()
rel = con.sql(sys.argv[1])
if rel is not None:
    rel.show(max_width=200)
if "--time" in sys.argv:
    print(f"({time.time() - t:.3f}s)")
