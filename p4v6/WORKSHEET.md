# Worksheet: two sites, one entry point, HTTPS

1. **Second app.** Apply `api.yaml`. Paste `kubectl get deploy,svc`.
2. **Certificate.** Sign one certificate for both names with `lab-sites.ext` and create the `lab-tls` secret. Paste `openssl x509 -in sites.crt -noout -ext subjectAltName`.
3. **Ingress.** Apply `ingress.yaml`. Paste `kubectl get ingress` and the answers from both hostnames over HTTPS.
4. **Gaps.** Paste the status line for plain HTTP, and the status code and certificate subject for `other.lab.example`.
5. **Gateway API.** Turn on the Gateway provider, delete the Ingress, apply `gateway.yaml`. Paste the route status (`Accepted`, `ResolvedRefs`), both HTTPS answers, and the `301` with its `Location`.

**Reflect:** who should own the Gateway in your organization, and who should own each HTTPRoute?
