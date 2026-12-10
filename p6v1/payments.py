"""payments: a fake card processor. POST /charge {"order_id", "amount", "card"}.
Cards ending in 0002 are declined. Settings: SLOW_MS (extra delay per charge; 0)."""
import os, random, time
from flask import request, jsonify
from telemetry import create_app

app, log = create_app()


@app.post("/charge")
def charge():
    body = request.get_json(force=True)
    time.sleep(random.uniform(0.02, 0.06) + int(os.environ.get("SLOW_MS", "0")) / 1000)
    if str(body.get("card", "")).endswith("0002"):
        log.warning("card declined", extra={"fields": {"order_id": body.get("order_id"), "reason": "insufficient_funds"}})
        return jsonify(status="declined", reason="insufficient_funds"), 402
    log.info("charged", extra={"fields": {"order_id": body.get("order_id"), "amount": body.get("amount")}})
    return jsonify(status="charged")


if __name__ == "__main__":
    from waitress import serve
    serve(app, host="0.0.0.0", port=int(os.environ.get("PORT", "8080")), threads=8)
