// node shot.js <url> <out.png> [width height wait_ms]
const { chromium } = require('playwright');
(async () => {
  const [url, out, w = '1600', h = '900', wait = '6000'] = process.argv.slice(2);
  const b = await chromium.launch({ args: ['--no-proxy-server'] });
  const p = await b.newPage({ viewport: { width: +w, height: +h }, ignoreHTTPSErrors: true, colorScheme: 'light' });
  await p.goto(url, { waitUntil: 'networkidle' });
  await p.waitForTimeout(+wait);
  await p.screenshot({ path: out });
  await b.close();
})();
