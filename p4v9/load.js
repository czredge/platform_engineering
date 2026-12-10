// k6 load test: each virtual user calls /burn (about 50 ms of CPU work) in a loop
import http from 'k6/http';
import { check } from 'k6';

export const options = {
  vus: 20,
  duration: '3m',
};

const TARGET = __ENV.TARGET || 'http://hello';

export default function () {
  const res = http.get(`${TARGET}/burn?ms=50`);
  check(res, { 'status is 200': (r) => r.status === 200 });
}
