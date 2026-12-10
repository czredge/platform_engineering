# Review checklist

Check your design against every line before you present. A reviewer will ask about any line you can't tick.

## The document

- [ ] The goal and limits fit in a few sentences, and the limits have numbers (budget, RTO, RPO).
- [ ] One diagram, which someone can follow in thirty seconds.
- [ ] Every section from the template is filled in.
- [ ] The decision table has at least five rows, each with a reason, an alternative, and when you'd revisit it.

## Security

- [ ] Only the load balancer is reachable from the internet.
- [ ] No database, node or server has a public address.
- [ ] No security rule allows SSH or a database port from `0.0.0.0/0`.
- [ ] People sign in through single sign-on with MFA; the root/owner is used only for named tasks.
- [ ] The pipeline and the pods have no long-lived keys, and each role does one job.
- [ ] No secret is in code, variables or Git.

## Reliability

- [ ] Everything important runs in two zones: nodes, load balancer, database standby.
- [ ] Every service has several replicas and a disruption budget that allows one at a time.
- [ ] Backups have a retention period, and the design says how often a restore is tested.
- [ ] The recovery targets are met by something in the design, and the failure table says what.
- [ ] The upgrade plan keeps the cluster in standard support.

## Cost

- [ ] Every price comes from the pricing calculator, for your region, with the date.
- [ ] The three biggest lines are marked, with at least one way to reduce each.
- [ ] Hourly charges (control plane, NAT gateway, load balancer) are counted for a whole month.
- [ ] The answer to "is the budget realistic?" is honest.

## The presentation (five minutes)

- [ ] The problem in thirty seconds.
- [ ] The diagram in a minute.
- [ ] Three decisions in a minute and a half.
- [ ] The cost in a minute.
- [ ] How it fails in a minute.
- [ ] Recorded, or presented to someone who asked questions.
