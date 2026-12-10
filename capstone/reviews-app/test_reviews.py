"""Unit tests for input checks (no database needed)."""
import os
os.environ.setdefault("DATABASE_URL", "postgresql://none")
import reviews
c = reviews.app.test_client()
def test_rejects_bad_stars(): assert c.post("/reviews", json={"sku": "mug", "stars": 9, "text": "x"}).status_code == 400
def test_rejects_long_text(): assert c.post("/reviews", json={"sku": "mug", "stars": 5, "text": "x" * 501}).status_code == 400
def test_rejects_missing_sku(): assert c.post("/reviews", json={"stars": 5, "text": "ok"}).status_code == 400
