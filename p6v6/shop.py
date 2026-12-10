"""shop: the storefront API. GET /products, POST /checkout {"items": [{"sku", "qty"}], "card"}.
Settings: DATABASE_URL, PAYMENTS_URL."""
import os, uuid
import psycopg, requests
from flask import request, jsonify
from opentelemetry import trace
from telemetry import create_app

app, log = create_app()
DB = os.environ.get("DATABASE_URL", "postgresql://shop:shop@postgres:5432/shop")
PAYMENTS = os.environ.get("PAYMENTS_URL", "http://payments")


tracer = trace.get_tracer("shop")


def db():
    with tracer.start_as_current_span("db connect"):   # a new connection for every request
        return psycopg.connect(DB, autocommit=True, client_encoding="utf8")


def init():
    with db() as c:
        c.execute("CREATE TABLE IF NOT EXISTS products (sku text PRIMARY KEY, name text, price numeric)")
        c.execute("CREATE TABLE IF NOT EXISTS orders (id text PRIMARY KEY, total numeric, status text, created timestamptz DEFAULT now())")
        c.execute("INSERT INTO products VALUES ('mug','Mug',12),('tee','T-shirt',20),('cap','Cap',15),('pin','Pin',3) ON CONFLICT DO NOTHING")


@app.get("/products")
def products():
    with db() as c:
        rows = c.execute("SELECT sku, name, price FROM products ORDER BY sku").fetchall()
    return jsonify([{"sku": s, "name": n, "price": float(p)} for s, n, p in rows])


@app.post("/checkout")
def checkout():
    body = request.get_json(force=True)
    order_id = uuid.uuid4().hex[:12]
    total = 0
    with db() as c:
        for item in body.get("items", []):   # one query per item
            row = c.execute("SELECT price FROM products WHERE sku = %s", (item["sku"],)).fetchone()
            if row is None:
                log.warning("unknown product", extra={"fields": {"order_id": order_id, "sku": item["sku"]}})
                return jsonify(error=f"unknown product {item['sku']}"), 400
            total += float(row[0]) * int(item.get("qty", 1))
        r = requests.post(f"{PAYMENTS}/charge", json={"order_id": order_id, "amount": total, "card": body.get("card", "")},
                          headers={"X-Request-Id": request.headers.get("X-Request-Id", "")}, timeout=5)   # pass the request ID on
        status = "paid" if r.ok else ("declined" if r.status_code == 402 else "payment_failed")
        c.execute("INSERT INTO orders (id, total, status) VALUES (%s, %s, %s)", (order_id, total, status))
    if r.status_code == 402:   # a declined card is a normal answer, not a server error
        log.warning("payment declined", extra={"fields": {"order_id": order_id}})
        return jsonify(order_id=order_id, status="payment_declined"), 402
    if not r.ok:
        log.error("checkout failed", extra={"fields": {"order_id": order_id, "payment_status": r.status_code}})
        return jsonify(order_id=order_id, status=status), 502
    log.info("checkout ok", extra={"fields": {"order_id": order_id, "total": total}})
    return jsonify(order_id=order_id, status=status, total=total)


if __name__ == "__main__":
    from waitress import serve
    init()
    serve(app, host="0.0.0.0", port=int(os.environ.get("PORT", "8080")), threads=8)
