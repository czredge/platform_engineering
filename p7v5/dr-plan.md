# DR plan: shop

| | target | why |
|---|---|---|
| RPO (data we can lose) | 1 hour | backups run hourly; an hour of orders can be re-entered from payment records |
| RTO (time to be back) | 30 minutes | checkout down longer than that costs more than this plan |

**What's backed up:** both databases (`postgres`: orders; `analytics`), hourly, to `s3://shop-backups` with restic.
Encrypted with a password kept outside the cluster. The backup key can only touch that one bucket.
**What isn't:** the shop's configuration. It's in Git (`p6v1/k8s/shop.yaml`), so restoring means re-applying it.
**Proof:** a restore drill each quarter, timed against the RTO, with row counts checked. A backup you haven't restored is a hope.
