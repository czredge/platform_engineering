# Try it: restore a managed database to just before a delete

**Cost:** check which database size your free offer covers. A restore creates a second database, charged too. Delete both, and the bucket, the same day.

## 1. Create the database

With the example (after `clv2` and `clv3/access`):

```
export TF_VAR_owner=your-name TF_VAR_delete_by=2026-12-31 TF_VAR_region=eu-west-1
tofu init && tofu apply
```

Or, in the console: RDS → Create database → PostgreSQL → the free-tier template, in the lab VPC, *Public access: No*, security group `lab-db`.

## 2. Connect from inside the VPC

The database is private: nothing outside the VPC can reach it. Connect from something in the `lab-app` group, such as one of the CL-V4 servers, through Session Manager (Systems Manager → Session Manager, no SSH needed; the server needs the SSM agent role and a way out, or VPC endpoints). Or use the RDS Query Editor, where your engine supports it.

The password is in Secrets Manager (`tofu output password_secret_arn`):

```
aws secretsmanager get-secret-value --secret-id <arn> --query SecretString --output text
psql "host=<endpoint> dbname=shop user=shopadmin sslmode=require"
```

## 3. Add rows, note the time, delete one

```sql
CREATE TABLE orders (id serial PRIMARY KEY, item text, created timestamptz DEFAULT now());
INSERT INTO orders (item) VALUES ('mug'), ('poster'), ('t-shirt');
SELECT now();                       -- note this time (UTC)
-- wait five minutes, then:
DELETE FROM orders WHERE item = 'poster';
SELECT now();                       -- the delete's time
```

## 4. Restore to a point just before the delete

Console: RDS → `lab-shop` → Actions → *Restore to point in time* → Custom, a time between your two notes → identifier `lab-shop-restored`, same subnet group and security group. Or:

```
aws rds restore-db-instance-to-point-in-time \
  --source-db-instance-identifier lab-shop \
  --target-db-instance-identifier lab-shop-restored \
  --restore-time 2026-12-10T10:04:00Z \
  --db-subnet-group-name lab-db \
  --vpc-security-group-ids <lab-db group id> \
  --no-publicly-accessible
date +%T                             # start the clock
aws rds wait db-instance-available --db-instance-identifier lab-shop-restored
date +%T                             # stop the clock
```

## 5. Check the row is back

Connect to the restored database's endpoint (same user and password) and run `SELECT * FROM orders;`: the poster is there. The original database still doesn't have it: compare before you switch.

## 6. Compare with your targets

| | Target (Stage 7) | Measured |
|---|---|---|
| RPO: data lost | | <seconds between your restore time and the delete> |
| RTO: time to restore | | <the clock, plus time to switch the app over> |

## 7. Delete both databases and the bucket

```
aws rds delete-db-instance --db-instance-identifier lab-shop-restored --skip-final-snapshot
tofu destroy
```

## Other clouds

Azure: Azure Database for PostgreSQL (flexible server) and Blob Storage. Google Cloud: Cloud SQL and Cloud Storage. Alibaba Cloud: ApsaraDB RDS and Object Storage Service. All four offer a standby, backups, and restores to a point in time.
