# Module project brief: the shop moves to the cloud

*Fictional brief for practice.*

## The situation

The shop has outgrown the lab. It runs today on one Kubernetes cluster you built and operate yourself: the storefront, the API, checkout, a PostgreSQL database, and product images and uploads in object storage. Leadership wants it on a public cloud before next year's holiday sale, and asks the platform team for a design they can review, with a monthly cost, before anything is built.

## What the shop needs

| Need | Detail |
|---|---|
| Users | About 2,000 visitors a day, ten times that during the sale week; mostly one country |
| Availability | Checkout stays up when a server, a node or a whole zone fails |
| Recovery targets | RTO: 1 hour. RPO: 5 minutes for orders; 24 hours for product images |
| Data | Orders and customers in PostgreSQL (about 20 GB, growing 1 GB a month); images and uploads (about 200 GB) |
| Delivery | The same Helm chart and Argo CD as today; the pipeline pushes images with no stored keys |
| Security | Nothing but the load balancer reachable from the internet; no long-lived keys; least privilege for people, pipelines and pods |
| Budget | Leadership's guess is "a few hundred dollars a month, outside the sale". Say whether that's realistic. |
| Team | Three engineers, one on call at a time |

## What to hand in

1. The design document, from `design-doc-template.md`, with one diagram.
2. The cost estimate, from `cost-estimate-template.md`, built with the provider's pricing calculator.
3. The other-cloud page, from `other-cloud-template.md`.
4. A five-minute recorded presentation.

Check everything against `review-checklist.md` before you present.

## Limits

- One provider for the design; the other-cloud page covers a second.
- Nothing needs to be built. If you build part of it, use the examples from CL-V2 to CL-V7, and destroy it the same day.
