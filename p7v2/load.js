// Steady shop traffic: browsing, checkouts, and some declined cards.
// k6 run -e RATE=5 -e DURATION=2m load.js
import http from 'k6/http';
import { check } from 'k6';

const BASE = __ENV.BASE || 'https://shop.lab.example';
export const options = {
  scenarios: { shoppers: { executor: 'constant-arrival-rate', rate: Number(__ENV.RATE || 5), timeUnit: '1s',
                           duration: __ENV.DURATION || '1m', preAllocatedVUs: 20, maxVUs: 100 } },
};
const skus = ['mug', 'tee', 'cap', 'pin'];

const rid = () => Math.random().toString(16).slice(2, 10) + Math.random().toString(16).slice(2, 10);

export default function () {
  const headers = { 'X-Request-Id': rid() };
  if (Math.random() < 0.6) {
    check(http.get(`${BASE}/products`, { headers }), { 'products 200': (r) => r.status === 200 });
    return;
  }
  const items = [];
  for (let i = 0; i < 1 + Math.floor(Math.random() * 3); i++) items.push({ sku: skus[Math.floor(Math.random() * skus.length)], qty: 1 });
  const card = Math.random() < 0.1 ? '4111111111110002' : '4111111111110001';   // about 1 in 10 is declined
  const r = http.post(`${BASE}/checkout`, JSON.stringify({ items, card }), { headers: Object.assign({ 'Content-Type': 'application/json' }, headers) });
  check(r, { 'checkout answered': (res) => res.status === 200 || res.status === 402 });
}
