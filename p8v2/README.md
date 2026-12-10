# P8-V2 · Self-Service Templates

Stage 8 · Internal Platforms and AI Workloads · Lesson 91 of 99

*Build a service template with safe defaults already in it, then a small script that creates the repository from it and opens one pull request for the namespace, quota, access, and Argo CD app. From nothing to a live HTTPS URL in under four minutes, with no tickets.*

**Video:** this lesson's video is linked from chapter P8-V2 of the [*Platform Engineering* companion book](https://payhip.com/b/azNZE).

## Goal

Create a new service from the template, from nothing to a live URL, and time it.

## Before you start

Skim P5-V4 (Argo CD), P5-V6 (policy as code), and P5-V7 (signing). Your Gitea, Argo CD, and gateway from Stages 4 and 5. Time: about 90 minutes, including the video.

## Files

This folder holds:

- [`WORKSHEET.md`](WORKSHEET.md)
- [`new-service.sh`](new-service.sh)
- [`service-template/.gitea/template`](service-template/.gitea/template)
- [`service-template/README.md`](service-template/README.md)
- [`service-template/catalog-info.yaml`](service-template/catalog-info.yaml)
- [`service-template/ci/gate.sh`](service-template/ci/gate.sh)
- [`service-template/deploy/base/deployment.yaml`](service-template/deploy/base/deployment.yaml)
- [`service-template/deploy/base/httproute.yaml`](service-template/deploy/base/httproute.yaml)
- [`service-template/deploy/base/kustomization.yaml`](service-template/deploy/base/kustomization.yaml)
- [`service-template/deploy/base/service.yaml`](service-template/deploy/base/service.yaml)
- [`service-template/deploy/envs/production/kustomization.yaml`](service-template/deploy/envs/production/kustomization.yaml)
- [`service-template/policies/no-privileged.yaml`](service-template/policies/no-privileged.yaml)
- [`service-template/policies/only-signed-images.yaml`](service-template/policies/only-signed-images.yaml)
- [`service-template/policies/require-digest.yaml`](service-template/policies/require-digest.yaml)
- [`service-template/runbook.md`](service-template/runbook.md)
- [`tenant.yaml.tmpl`](tenant.yaml.tmpl)

## Steps

1. Read the template first. Which of the twelve steps does each file replace?
2. Keep the Gitea token `new-service.sh` uses in a file outside Git, readable only by you.
3. Run the command with your own service name and team, and note the time.
4. Review the pull request the way the platform team would, with a server-side dry run. What would you refuse?
5. Merge it, wait for Argo CD, open the URL, and note the time.
6. Count which tickets are gone, and which are still left.

## You're done when

- [ ] Your new service answers over HTTPS, created from the template.
- [ ] You reviewed its pull request, and timed the whole path.
- [ ] You've listed the tickets that are gone and the ones that remain.

## If it doesn't work

- **The dry run says the namespace isn't found.** Namespaced objects can't be checked before their namespace exists. That's expected; the namespace itself should pass.
- **The service takes minutes to appear.** Argo CD polls Git on an interval. Add a webhook from Gitea to Argo CD.

## About this kit

Turn the twelve steps and six tickets into one command and one reviewed pull request.

```bash
# once: push service-template/ to Gitea as a template repository (Settings > Template, or "template": true in the API)
# a Gitea token that can create repositories, in ~/.config/gitea/token (chmod 600, never committed)
./new-service.sh wishlist shop    # CLUSTER_CONFIG = your cluster-config clone (default ~/cluster-config)
# review the pull request it opens in cluster-config, then merge it; Argo CD creates everything
kubectl -n argocd get app wishlist
curl --cacert ~/pki/ca.crt --resolve wishlist.lab.example:443:192.0.2.2 https://wishlist.lab.example/
```

- `service-template/`: the repository every new service starts from. `.gitea/template` lists the files where Gitea replaces `$REPO_NAME`.
  It holds the manifests (probes, limits, digest-pinned signed starter image, HTTPRoute on the wildcard certificate), the policy gate, the catalog file and a runbook stub.
- `tenant.yaml.tmpl`: namespace with a team label, quota, default limits, team access and the Argo CD application, all in one file.
- `new-service.sh`: generates the repository, records the owner, and opens the pull request.

A server-side dry run can't create objects inside a namespace that doesn't exist yet; it still checks the namespace and the Application against the cluster's policies.

## Safety

Run this lab only in your own practice lab. The names, addresses, and data are fictional. Some lessons break things on purpose: never do that on systems you don't own. The scripts are examples, not finished tools: read each one before you run it.
