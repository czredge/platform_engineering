// A short burst at the rate where the ramp started failing, to see *how* requests fail.
// k6 run -e RATE=90 burst.js --out json=burst.json
import http from 'k6/http';
const BASE = __ENV.BASE || 'https://shop.lab.example';
export const options = { scenarios: { burst: { executor: 'constant-arrival-rate', rate: Number(__ENV.RATE || 90), timeUnit: '1s', duration: '40s', preAllocatedVUs: 100, maxVUs: 400 } } };
http.setResponseCallback(http.expectedStatuses({ min: 200, max: 399 }, 402));
export default function () {
  if (Math.random() < 0.6) { http.get(`${BASE}/products`); return; }
  http.post(`${BASE}/checkout`, JSON.stringify({ items: [{ sku: 'mug', qty: 1 }], card: '4111111111110001' }), { headers: { 'Content-Type': 'application/json' } });
}
