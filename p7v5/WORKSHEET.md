# Worksheet: backup and disaster recovery

**Task:** back up the shop, delete its namespace, restore it, and time the restore against your RTO.

1. Write the targets: RPO (how much data you can lose) and RTO (how long you can be down), with a reason for each.
2. List what's backed up, what isn't, and why (what's already in Git?).
3. Use a backup key that can only touch the backup bucket. Prove another bucket is denied.
4. Record counts, back up, and check the repository.
5. Delete the namespace. Note the time.
6. Restore, timed. Record counts again. Which data was lost, and does it fit the RPO?
7. Compare the time against the RTO, and write down what would make the next restore faster.
