"""One pipeline run: land, check, transform. Records every run in analytics.pipeline_runs.

Usage: run.py [FIRST_DAY [LAST_DAY]]   (default: today, in UTC)
"""
import os, sys, datetime, subprocess, psycopg

today = datetime.datetime.now(datetime.timezone.utc).date()
first = datetime.date.fromisoformat(sys.argv[1]) if len(sys.argv) > 1 else today
last = datetime.date.fromisoformat(sys.argv[2]) if len(sys.argv) > 2 else first
db = psycopg.connect(os.environ["TARGET_DSN"], autocommit=True)
db.execute("""CREATE TABLE IF NOT EXISTS pipeline_runs (id serial PRIMARY KEY, job text, days text,
              started timestamptz DEFAULT now(), finished timestamptz, status text, error text)""")
run_id = db.execute("INSERT INTO pipeline_runs (job, days) VALUES (%s, %s) RETURNING id",
                    (os.environ.get("JOB_NAME", "manual"), f"{first}..{last}")).fetchone()[0]

def step(*cmd):
    print("+", " ".join(cmd), flush=True)
    subprocess.run([sys.executable, *cmd], check=True)

try:
    step("land.py", str(first), str(last))
    d = first
    while d <= last:
        step("checks.py", str(d)); d += datetime.timedelta(days=1)
    step("pipeline.py")
    db.execute("UPDATE pipeline_runs SET finished = now(), status = 'ok' WHERE id = %s", (run_id,))
except subprocess.CalledProcessError as e:
    db.execute("UPDATE pipeline_runs SET finished = now(), status = 'failed', error = %s WHERE id = %s", (" ".join(e.cmd[1:]), run_id))
    print(f"run {run_id} failed at: {' '.join(e.cmd[1:])}", flush=True)
    sys.exit(1)
print(f"run {run_id} ok: {first}..{last}", flush=True)
