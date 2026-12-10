"""reviews: product reviews for the shop.
GET /reviews/<sku>          the reviews for a product, newest first
POST /reviews               {"sku": "mug", "stars": 1-5, "text": "..."}
Settings: DATABASE_URL (keep ?connect_timeout=2 on it: fail fast, never hang), SERVICE_NAME, PORT."""
import os
import psycopg
from flask import request, jsonify
from telemetry import create_app

app, log = create_app()
DB = os.environ["DATABASE_URL"]


def db():
    return psycopg.connect(DB, autocommit=True, client_encoding="utf8")   # the database is SQL_ASCII: without this, text comes back as bytes


def init():
    with db() as c:
        c.execute("CREATE TABLE IF NOT EXISTS reviews (id bigserial PRIMARY KEY, sku text NOT NULL, stars int NOT NULL CHECK (stars BETWEEN 1 AND 5),"
                  " text text NOT NULL, created timestamptz NOT NULL DEFAULT now())")


@app.get("/")
def index():
    return jsonify(service="reviews", endpoints=["GET /reviews/<sku>", "POST /reviews"])


@app.get("/ready")
def ready():   # ready only when the database answers
    try:
        with db() as c:
            c.execute("SELECT 1")
        return "ok\n"
    except psycopg.Error:
        return "database unavailable\n", 503


@app.get("/reviews/<sku>")
def list_reviews(sku):
    with db() as c:
        rows = c.execute("SELECT stars, text, created FROM reviews WHERE sku = %s ORDER BY created DESC LIMIT 20", (sku,)).fetchall()
    return jsonify(sku=sku, reviews=[{"stars": s, "text": t, "created": d.isoformat()} for s, t, d in rows])


@app.post("/reviews")
def add_review():
    r = request.get_json(silent=True) or {}
    if not isinstance(r.get("stars"), int) or not 1 <= r["stars"] <= 5 or not isinstance(r.get("text"), str) or not 0 < len(r["text"]) <= 500 or not r.get("sku"):
        return jsonify(error="need sku, stars 1-5 and text up to 500 characters"), 400
    with db() as c:
        rid = c.execute("INSERT INTO reviews (sku, stars, text) VALUES (%s, %s, %s) RETURNING id", (r["sku"], r["stars"], r["text"])).fetchone()[0]
    return jsonify(id=rid), 201


if __name__ == "__main__":
    from waitress import serve
    init()
    serve(app, host="0.0.0.0", port=int(os.environ.get("PORT", "8080")), threads=8)
