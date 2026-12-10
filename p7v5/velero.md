# The same plan with Velero (on a cluster that can pull its images)

velero install --provider aws --plugins velero/velero-plugin-for-aws --bucket shop-backups \
  --secret-file ./credentials-velero --use-node-agent --backup-location-config s3Url=http://192.0.2.2:8333,s3ForcePathStyle=true,region=us-east-1
velero schedule create shop-hourly --schedule="0 * * * *" --include-namespaces shop --default-volumes-to-fs-backup --ttl 168h
velero backup create shop-drill --include-namespaces shop --default-volumes-to-fs-backup --wait
velero restore create --from-backup shop-drill --wait
