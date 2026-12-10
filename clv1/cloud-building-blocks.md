# Cloud building blocks, and what they cost

What Module 1 builds, which parts charge money, and how. Prices change and differ by region, so this list gives **no prices**: look up each line in your provider's pricing calculator (links in `try-it.md`) before you build, and check billing the day after.

| Lesson | What it builds | Free | Charges by the hour | Charges by use |
|---|---|---|---|---|
| CL-V1 | Account, MFA, groups, single sign-on, budget | All of it | | |
| CL-V2 | Network: VPC, four subnets, route tables, internet gateway | VPC, subnets, route tables, internet gateway | NAT gateway (off by default); public IPv4 addresses | NAT gateway traffic; traffic between zones |
| CL-V3 | Security groups, network ACL | Both | | Reachability Analyzer, per analysis |
| CL-V4 | Load balancer, two small servers | | Load balancer; servers (small ones may be in your free offer) | Load balancer capacity units; traffic |
| CL-V5 | DNS failover | | | Hosted zone per month; health checks per month; DNS queries |
| CL-V6 | Managed Kubernetes | | Control plane, from the moment it exists; nodes; NAT gateway | Image storage in the registry |
| CL-V7 | Managed PostgreSQL, a bucket | | Database instance (double with a standby) | Database storage and backups beyond the free amount; bucket storage, requests |
| CL-V8 | kind on the lab VM | All of it | | |
| CL-V9 | A design on paper | All of it | | |

## Habits that keep the bill at zero

- Set the budget alert first (CL-V1).
- Tag everything with an owner and a delete-by date; the examples do it for you.
- Leave `create_nat_gateway = false` unless a lesson needs it, and destroy the same day.
- Destroy with the same tool you built with: `tofu destroy`.
- Check billing the next day. Charges can take a few hours to show.
