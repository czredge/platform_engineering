// Capacity test: raise the request rate in steps until the shop breaks.
// k6 run ramp.js      (the same mix as load.js: 60% browsing, 40% checkouts)
import http from 'k6/http';
import { check } from 'k6';

const BASE = __ENV.BASE || 'https://shop.lab.example';
export const options = {
  scenarios: {
    ramp: {
      executor: 'ramping-arrival-rate', startRate: 10, timeUnit: '1s', preAllocatedVUs: 50, maxVUs: 400,
      stages: [
        { target: 20, duration: '30s' }, { target: 20, duration: '1m' },
        { target: 40, duration: '30s' }, { target: 40, duration: '1m' },
        { target: 60, duration: '30s' }, { target: 60, duration: '1m' },
        { target: 80, duration: '30s' }, { target: 80, duration: '1m' },
        { target: 100, duration: '30s' }, { target: 100, duration: '1m' },
        { target: 120, duration: '30s' }, { target: 120, duration: '1m' },
      ],
    },
  },
  thresholds: { http_req_failed: [{ threshold: 'rate<0.05', abortOnFail: true, delayAbortEval: '30s' }] },  // stop once it's clearly broken
};
http.setResponseCallback(http.expectedStatuses({ min: 200, max: 399 }, 402));   // a declined card is not a failure
const skus = ['mug', 'tee', 'cap', 'pin'];
export default function () {
  if (Math.random() < 0.6) { check(http.get(`${BASE}/products`), { 'products 200': (r) => r.status === 200 }); return; }
  const items = [{ sku: skus[Math.floor(Math.random() * 4)], qty: 1 }];
  const card = Math.random() < 0.1 ? '4111111111110002' : '4111111111110001';
  const r = http.post(`${BASE}/checkout`, JSON.stringify({ items, card }), { headers: { 'Content-Type': 'application/json' } });
  check(r, { 'checkout answered': (res) => res.status === 200 || res.status === 402 });
}
