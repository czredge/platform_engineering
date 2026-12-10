# Capacity note: shop (checkout and browsing), lab cluster

**Tested:** k6 `ramp.js`, the normal traffic mix (60% browsing, 40% checkout), stepped arrival rate, plus the usual 5 req/s background. 2 shop pods, 2 payments pods, 1 Postgres, one 2-CPU node.

| rate (req/s) | p95 | errors | notes |
|---|---|---|---|
| 5 (today's normal) | 95 ms | 0% | |
| 32 | 99 ms | 0% | |
| 63 | 246 ms | 0% | |
| 82 | 450 ms | 0% at the app | the knee: latency doubles |
| 90 (burst) | - | 99.9% 503 | readiness probes time out (1 s), both pods leave the Service, Traefik has no backend |
| 90, probe fixed | 3.8 s | 0% | slow but working; only 46 req/s actually served |

**Limit:** 60 req/s with p95 under 300 ms. Above about 80 req/s it used to fall off a cliff (see the burst); now it slows down instead.
**Headroom:** 12x today's normal rate (5 req/s).
**Saturation:** node CPU, shared by the shop and Postgres (each about 0.6 cores at 80 req/s); the app's error rate stayed at 0% while users got 503s, so measure at the edge.

**Actions**
1. Alert when the 15-minute request rate passes 45 req/s (75% of the limit). Owner: platform team.
2. Done: readiness probe timeout 1 s → 3 s, failureThreshold 3 → 5. Retested at 90 req/s: 0% errors instead of 99.9%, but p95 3.8 s, so the limit stays 60.
3. Before a sale or campaign: retest, and add a third shop replica on a second node. Owner: platform team.

Retest after any change to the app, its resources, or the node size.
