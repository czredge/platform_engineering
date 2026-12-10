# The platform we have: capabilities, tools, owners

| capability | tool in the lab | owner | can a team do it alone? |
|---|---|---|---|
| source and reviews | Gitea | platform | yes |
| build, test, scan, sign | pipeline + registry + cosign | platform | copy and edit |
| deploy | Argo CD (GitOps) | platform | no: ticket for each app |
| run | Kubernetes namespaces, quotas, policies | platform | no: ticket |
| traffic | Traefik, Gateway API, TLS | platform | no: ticket for names and certificates |
| observe | Prometheus, Loki, Tempo, dashboards, alerts | platform | partly: scraping yes, alert routing no |
| secrets and config | Kubernetes Secrets | platform | no: ticket |
| recover | backups, restore drills | platform | no |
