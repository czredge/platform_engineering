# Worksheet: from five noisy alerts to two good ones

1. Load `alerts-noisy.yaml`. After 10 minutes of normal traffic, how many pages did on call get? Was anything wrong for customers?
2. For each of the five, write: what would a customer notice? If nothing, it isn't a page.
3. Fix the measurement first: a declined card is not a server error. Make the shop answer 402.
4. Write two symptom alerts with `for:`, a summary, a description, a runbook link and a dashboard link.
5. Write unit tests. Include a case that must **not** fire. Run `promtool test rules`.
6. Write the two runbooks. Could someone new follow them at 3 a.m.?
7. Break payments on purpose. How long until the page? How long until "resolved"? Did the runbook lead you to the cause?
