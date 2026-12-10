# P4-V6 · Ingress and the Gateway API

Stage 4 · Containers and Kubernetes · Lesson 45 of 99

*Services are for inside the cluster. To serve real sites, put one entry point in front. Route two hostnames to two apps over HTTPS, first with an Ingress, then with the newer Gateway API, including an HTTP-to-HTTPS redirect.*

**Video:** this lesson's video is linked from chapter P4-V6 of the [*Platform Engineering* companion book](https://payhip.com/b/azNZE).

## Goal

Route two hostnames to two Services over HTTPS.

## Before you start

Your cluster and Services from P4-V4. Skim P3-V4, which built the lab CA. Time: about 75 minutes, including the video.

## Files

This folder holds:

- [`WORKSHEET.md`](WORKSHEET.md)
- [`api.yaml`](api.yaml)
- [`gateway.yaml`](gateway.yaml)
- [`ingress.yaml`](ingress.yaml)
- [`lab-sites.ext`](lab-sites.ext)
- [`traefik-gateway-provider.yaml`](traefik-gateway-provider.yaml)

You create these as you work through the steps: `hello.lab.example`.

## Steps

1. Deploy the `api` app, and create the TLS Secret from a certificate with both names, signed by your lab CA:
```
kubectl apply -f api.yaml
kubectl create secret tls lab-tls --cert=lab.crt --key=lab.key
```
2. Apply the Ingress, and test both hosts against the node's address:
```
kubectl apply -f ingress.yaml
for h in hello api; do
  curl -s --cacert ca.crt --resolve $h.lab.example:443:<node IP> https://$h.lab.example/
done
```
3. Find the two gaps: plain HTTP to `hello.lab.example` still gets 200, and an unknown host gets 404 with the default certificate (`curl -vk` shows it).
4. Enable the Gateway API provider with the folder's HelmChartConfig, delete the Ingress, and apply the Gateway and routes. Check `kubectl get httproute -o wide` for `Accepted`.
5. Apply the redirect route, and prove plain HTTP gets a 301 with a `Location` of `https://`.

## You're done when

- [ ] Both hostnames answer from their own app over HTTPS, at the same address.
- [ ] You've shown the Ingress's two gaps.
- [ ] With the Gateway API, plain HTTP gets a 301 to HTTPS.

## If it doesn't work

- **curl fails before reaching the cluster.** A proxy setting may be sending it elsewhere. Unset `https_proxy` for the test, or add `--noproxy '*'`.
- **The HTTPRoute isn't `Accepted`.** The Gateway API provider isn't on, or the route's `parentRefs` don't match the Gateway's name and listener.

## About this kit

Builds on the previous labs (Deployment and Service `hello`). k3s includes the Traefik ingress controller.

| File | What it is |
|---|---|
| `api.yaml` | a second app, `api` (Deployment + Service) |
| `lab-sites.ext` | certificate extensions with both hostnames |
| `ingress.yaml` | an Ingress routing two hostnames over HTTPS |
| `traefik-gateway-provider.yaml` | turns on Traefik's Gateway API support in k3s (copy to `/var/lib/rancher/k3s/server/manifests/`) |
| `gateway.yaml` | a Gateway, two HTTPRoutes and an HTTP-to-HTTPS redirect |
| `WORKSHEET.md` | the task, step by step |

```bash
kubectl apply -f api.yaml
# a lab CA and one certificate for both names (see the TLS lesson's make-lab-ca.sh), then:
kubectl create secret tls lab-tls --cert=sites.crt --key=sites.key
kubectl apply -f ingress.yaml
NODE=<your node IP>
curl -s --resolve hello.lab.example:443:$NODE --cacert ca.crt https://hello.lab.example
```

These are examples for your practice lab: read them before you run them.

## Safety

Run this lab only in your own practice lab. The names, addresses, and data are fictional. Some lessons break things on purpose: never do that on systems you don't own. The scripts are examples, not finished tools: read each one before you run it.
