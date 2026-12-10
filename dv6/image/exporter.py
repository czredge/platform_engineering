"""Exposes pipeline health for Prometheus, measured from the data itself."""
import os, http.server, psycopg

QUERY = """SELECT
  (SELECT extract(epoch FROM max(finished)) FROM pipeline_runs WHERE status = 'ok'),
  (SELECT (status = 'failed')::int FROM pipeline_runs WHERE finished IS NOT NULL ORDER BY id DESC LIMIT 1),
  (SELECT extract(epoch FROM now() - max(created)) FROM raw_orders),
  (SELECT count(*) FROM pipeline_runs WHERE status = 'failed')"""

class H(http.server.BaseHTTPRequestHandler):
    def do_GET(self):
        try:
            with psycopg.connect(os.environ["TARGET_DSN"], connect_timeout=5) as db:
                ok_ts, failed, age, fails = db.execute(QUERY).fetchone()
            body = (f"orders_pipeline_last_success_timestamp_seconds {ok_ts or 0}\n"
                    f"orders_pipeline_last_run_failed {failed or 0}\n"
                    f"orders_data_age_seconds {age if age is not None else -1}\n"
                    f"orders_pipeline_failed_runs_total {fails}\n"
                    "orders_pipeline_exporter_up 1\n")
        except Exception as e:
            body = "orders_pipeline_exporter_up 0\n"
        self.send_response(200); self.send_header("Content-Type", "text/plain; version=0.0.4"); self.end_headers()
        self.wfile.write(body.encode())
    def log_message(self, *a): pass

http.server.HTTPServer(("", 9108), H).serve_forever()
