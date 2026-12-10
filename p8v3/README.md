# P8-V3 · Multi-Tenancy: Namespaces, RBAC and Quotas

Stage 8 · Internal Platforms and AI Workloads · Lesson 92 of 99

*Check what a team member can really do with kubectl auth can-i, run more pods than the quota allows, and test whether one tenant can reach another team's database. It can. Find who depends on it first, then close it with a network policy and put the fix in the template.*

**Video:** this lesson's video is linked from chapter P8-V3 of the [*Platform Engineering* companion book](https://payhip.com/b/azNZE).

## Goal

Prove the isolation between two teams, and fix one gap you find.

## Before you start

Skim P1-V8 (least privilege) and P4-V5 (RBAC on Secrets). The wishlist service from P8-V2, and the pipeline from Module 2. Time: about 90 minutes, including the video.

## Files

This folder holds:

- [`WORKSHEET.md`](WORKSHEET.md)
- [`network.yaml`](network.yaml)
- [`tenant.yaml.tmpl`](tenant.yaml.tmpl)

## Steps

1. List the tenants, and which ones have no quota: `kubectl get resourcequota -A`
2. Check access as a team member, never as admin, with `kubectl auth can-i --as`.
3. Run more pods than the quota allows, and find where the refusal shows up.
4. Test the network from one tenant to another tenant's database.
5. Before you block anything, find who depends on it, listing Secret keys without printing values.
6. Fix it with network policy, prove both sides, check monitoring still works, and put the fix in the template.

## You're done when

- [ ] You've checked access as a team member, with yes and no answers that make sense.
- [ ] You've seen the quota refuse pods, and found the refusal in the events.
- [ ] One tenant can't reach another's database, the real dependency still works, and the template has the fix.

## If it doesn't work

- **The policies are accepted but nothing is blocked.** Your network plugin may not enforce NetworkPolicy. k3s does out of the box; check yours.
- **A scheduled job fails after adding policies.** A new pod can start before the policy lets it through. Add a short wait-for-dependency loop to the job.

## About this kit

Prove that one team can't touch another's work, can't use more than its share, and can't reach another team's database.

```bash
# what a member of team-shop may do (impersonation needs cluster-admin)
kubectl auth can-i create deployments -n wishlist --as=alice --as-group=team-shop
kubectl auth can-i create deployments -n search   --as=alice --as-group=team-shop
# the quota stops a runaway deployment
kubectl --as=alice --as-group=team-shop -n wishlist create deployment load --image=<toolbox image by digest> --replicas=12 -- sleep infinity
kubectl -n wishlist get events --field-selector reason=FailedCreate
# can a tenant reach another team's database?
kubectl -n wishlist run probe --rm -i --restart=Never --image=<toolbox image by digest> -- bash -c 'timeout 3 bash -c "</dev/tcp/postgres.shop/5432" && echo open || echo blocked'
```

- `tenant.yaml.tmpl`: the golden path's tenant, now with a default network policy: same namespace, the gateway and Prometheus only.
- `network.yaml`: the shop's policies, including the reviewed exception for the data team's pipeline.

Before you add a deny policy, find who depends on the service. Connection strings often live in Secrets, so search them by key name without printing values.
The lab's k3s enforces NetworkPolicy out of the box; some clusters need a network plugin that does.

**Found after recording:** the shop's hourly backup job failed once these policies were in place. A brand-new pod can start before the policy lets it through, and a job that connects immediately gets "connection refused". The fix: wait for the database (up to 60 s) before connecting. After adding a policy, test scheduled jobs too, not just long-running pods.

## Safety

Run this lab only in your own practice lab. The names, addresses, and data are fictional. Some lessons break things on purpose: never do that on systems you don't own. The scripts are examples, not finished tools: read each one before you run it.
