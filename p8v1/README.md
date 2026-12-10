# P8-V1 · What an Internal Developer Platform Is

Stage 8 · Internal Platforms and AI Workloads · Lesson 90 of 99

*Take stock of a real platform built from Git, a pipeline, a registry, GitOps, Kubernetes, and observability. Count what a team has to ask for to ship one new service, then define the golden path and how you'll measure whether the platform works.*

**Video:** this lesson's video is linked from chapter P8-V1 of the [*Platform Engineering* companion book](https://payhip.com/b/azNZE).

## Goal

Map your platform, and write the promise it makes to its users.

## Before you start

Your platform from Stages 4 to 7. Time: about 60 minutes, including the video.

## Files

This folder holds:

- [`WORKSHEET.md`](WORKSHEET.md)
- [`idp-goals.md`](idp-goals.md)
- [`new-service-today.md`](new-service-today.md)
- [`platform-map.md`](platform-map.md)

## Steps

1. List the capabilities, the tool behind each, who owns it, and whether a team can do it alone.
2. Write every step to ship one new service today, and count the tickets.
3. Name the users and the product owner.
4. Write the promise in one sentence, and the golden path that keeps it.
5. Pick three measures, with today's value and a target.

## You're done when

- [ ] Your map shows each capability, its owner, and whether it needs a ticket.
- [ ] You've counted the steps and tickets to ship one new service.
- [ ] Your promise, golden path, and three measures with targets are written down.

## About this kit

Map the platform you have, count what a team must ask for, and write down what the platform should promise.

```bash
# what's on the platform today
curl -s http://git.lab.example:3000/api/v1/orgs/platform/repos | jq -r '.[].name'
curl -s http://192.0.2.2:5000/v2/_catalog | jq -r '.repositories[]'
kubectl -n argocd get applications
kubectl get ns -l team -L team
# how much of shipping a service needs the platform team
grep '^| [0-9]' new-service-today.md | cut -d'|' -f4 | sort | uniq -c
```

- `platform-map.md`: each capability, the tool, the owner, and whether a team can do it alone.
- `new-service-today.md`: every step to ship a new service today, and who does it.
- `idp-goals.md`: users, the promise, the golden path, and how you'll measure it.

## Safety

Run this lab only in your own practice lab. The names, addresses, and data are fictional. Some lessons break things on purpose: never do that on systems you don't own. The scripts are examples, not finished tools: read each one before you run it.
