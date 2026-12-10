# Worksheet: one failed checkout

1. Deploy Loki and the collector. Paste `logcli labels service_name`.
2. Turn on ingress access logs. Check that one line includes the `X-Request-Id` header.
3. Send traffic with `load.js` (it sets `X-Request-Id`). Find three failed checkouts with LogQL.
4. Pick one. Find **every** log line behind it: ingress, shop and payments. Paste them in time order.
5. Count errors and warnings per service over 10 minutes. Then count declined cards by reason.
6. Which fields did you filter on in the log line, and which were labels? Why shouldn't `request_id` be a label?
