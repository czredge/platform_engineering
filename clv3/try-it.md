# Try it: the three-group chain

## 1. Write the chain as a table first

| From | To | Port | Why |
|---|---|---|---|
| Internet | Load balancer (`lab-lb`) | 443 | The front door |
| Load balancer | App servers (`lab-app`) | 8080 | Requests and health checks |
| App servers | Database (`lab-db`) | 5432 | Queries |

## 2. Apply the network, then the access example

Set your tag values once for every example in this module:

```
export TF_VAR_owner=your-name TF_VAR_delete_by=2026-12-31 TF_VAR_region=eu-west-1
cd ../clv2 && tofu init && tofu apply -var-file=example.tfvars
cd ../clv3/access && tofu init && tofu apply
```

The access example finds the network by its tags, so the two stay separate: you can destroy and rebuild either one.

## 3. Read the rules in the console

VPC → Security groups. Open each of `lab-lb`, `lab-app` and `lab-db`. The app and database rules name a **group** as the source (`sg-...`), not an address. Every rule has a description.

VPC → Network ACLs → `lab-public-acl`: rule 50 denies `198.51.100.0/24`, 100 allows 443, 110 allows the replies on 1024–65535, and `*` denies the rest.

## 4. Prove the database can't be reached from the internet

**By hand (free):** follow the chain from the internet to `lab-db`. Write down, for each step, the rule that would have to allow it:

| Step | Rule needed | Exists? |
|---|---|---|
| Internet → database subnet | A route from the internet gateway to a private subnet | No: the private route table has no internet route |
| Internet → `lab-db` on 5432 | An ingress rule on `lab-db` from `0.0.0.0/0` (or any address range) | No: its only source is `lab-app` |
| Database has a public address | `publicly_accessible = true` (CL-V7) | No |

**With Reachability Analyzer (charged per analysis):** VPC → Reachability Analyzer → Create and analyze path. Source: the internet gateway. Destination: a network interface in `lab-db` (you need a database or an instance in it, as in CL-V7). Port 5432. The result is *Not reachable*, with the blocking component named.

An example to read: a scanner at `203.0.113.7` (a documentation address) tries 5432. The route table stops it first; if it somehow got into the VPC, `lab-db` would still drop it, because its only source is the app group.

## 5. Destroy both, in reverse order

```
tofu destroy                                # in clv3/access
cd ../../clv2 && tofu destroy -var-file=example.tfvars
```

## Other clouds

Azure: network security groups (`azurerm_network_security_group`), stateful, on a subnet or a network card; use application security groups to name tiers instead of addresses. Google Cloud: firewall rules on the network (`google_compute_firewall`), targeted by network tags or service accounts. Alibaba Cloud: security groups and network ACLs, as on AWS.
