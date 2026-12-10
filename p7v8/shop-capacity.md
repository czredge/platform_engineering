# Runbook: ShopNearCapacity

**What it means:** the shop has served more than 45 req/s for 15 minutes: 75% of its tested limit (60 req/s, see `shop/capacity.md`). Nothing is broken yet. Above about 80 req/s, checkout gets slow fast.
**Ticket, not a page**, unless CheckoutSlow or a burn-rate alert fires too.

1. Is it real traffic? Look at the request rate by route and by client on the shop dashboard. A runaway client or a bot is a different fix (rate limit it).
2. If it's real: add shop capacity. `kubectl -n shop scale deploy/shop --replicas=3` only helps if the node has CPU to spare: check node CPU first. The database shares that CPU.
3. Tell the shop team, and plan: more nodes, or a capacity test at the new level so the limit stays true.
