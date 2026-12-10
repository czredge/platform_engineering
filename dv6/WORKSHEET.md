# Worksheet: a pipeline that runs without you

1. Deploy the CronJob and run it once by hand. Read the log: which steps ran, and how long did it take?
2. Stop the object storage (or point the secret at a wrong endpoint), run it again, and watch the retries. How many pods ran? Did retrying help? Put it back and run once more.
3. Backfill last week. Why is it safe to rerun days that were already landed?
4. Look at `pipeline_runs`. What does it tell you that `kubectl get jobs` forgets after three runs?
5. Suspend the CronJob and wait for `OrdersDataStale`. How long did it take to fire, and why that long? Follow the runbook to catch up.
6. Write down: if this report is read at 8:00 each morning, what's the latest time the pipeline can fail and still be fixed in time? Does the alert reach someone before then?
