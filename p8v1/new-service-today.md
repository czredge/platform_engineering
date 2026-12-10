# Shipping a new service today: what a team has to do

| # | step | who does it | how |
|---|---|---|---|
| 1 | create a Git repository | team | Gitea |
| 2 | write a Dockerfile that passes the image policy | team | copy one from another service |
| 3 | set up the pipeline (build, test, scan, sign, push) | team | copy and edit a workflow |
| 4 | ask for a namespace with quotas | platform team | ticket |
| 5 | ask for RBAC for the team's group | platform team | ticket |
| 6 | write Deployment, Service, HTTPRoute, probes, limits | team | copy YAML, fix policy failures |
| 7 | ask for an Argo CD application | platform team | ticket |
| 8 | ask for a DNS name and a certificate | platform team | ticket |
| 9 | add metrics scraping and log labels | team | annotations, read the docs |
| 10 | ask for a dashboard and alert routing | platform team | ticket |
| 11 | ask for database credentials as a Secret | platform team | ticket |
| 12 | write runbooks for the alerts | team | copy the template |
