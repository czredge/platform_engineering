# Try it: a failover plan across two regions

## 1. Fill in the plan

Copy `failover-plan-template.md`, and fill in every table for the shop: the regions, the health check, the TTL, how data reaches the secondary, your RTO and RPO (Stage 7 has the shop's targets), how you'll test it, and how you'll fail back.

## 2. Read the example

`dns-failover/main.tf` builds exactly what the plan describes on Route 53: one health check on the primary, and two failover records for the same name. Find in it: the check's path, interval and threshold, and the TTL.

## 3. If you have a domain: build it

You need a public hosted zone for the domain in Route 53 (it charges per month), and the service in two regions. The CL-V4 example works: apply `clv2`, `clv3/access` and `clv4/load-balancer` with `TF_VAR_region` set to one region, then copy the three folders and apply them again with the other. Health checks also charge per month.

```
export TF_VAR_owner=your-name TF_VAR_delete_by=2026-12-31
cd dns-failover
tofu init
tofu apply -var domain=<your-domain> \
           -var primary_endpoint=<primary LB DNS name> \
           -var secondary_endpoint=<secondary LB DNS name>
```

Then test it:

```
while true; do date +%T; dig +short app.<your-domain> CNAME; curl -s -m 2 http://app.<your-domain>/; sleep 5; done
```

Stop both primary servers (or delete the primary's target group attachments). The health check turns unhealthy after about 90 seconds; within about a minute more, the name points to the secondary, and the answers come from its servers. Start the servers again to watch it fail back.

Destroy the DNS example first, then both regions' examples.

## 4. No domain? Read the provider's tutorial instead

Search the Route 53 documentation for "Configuring DNS failover". Then compare it with the example and your plan.

## Other clouds

Azure: Traffic Manager (DNS) or Front Door (a global entry point). Google Cloud: Cloud DNS routing policies with health checks, or a global load balancer. Alibaba Cloud: Global Traffic Manager.
