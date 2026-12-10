# Worksheet: data that survives

1. **No volume.** Apply `postgres-no-volume.yaml`, create a table with two rows, delete the pod, and query again. Paste the error.
2. **Storage class.** Paste `kubectl get storageclass`. What do `RECLAIMPOLICY` and `VOLUMEBINDINGMODE` mean?
3. **StatefulSet.** Apply `postgres-statefulset.yaml`. Paste `kubectl get pvc,pv`. Why is the pod called `postgres-0`?
4. **Survive a restart.** Create the table, delete `postgres-0`, wait until Ready, and paste the query result.
5. **Where is it?** Find the volume's directory on the node and list it. Which node is the volume tied to, and what does that mean if that node dies?
6. **Bonus.** Remove the `PGDATA` setting from a copy of the StatefulSet, start it with a new volume, and paste the error. Why does it happen?

**Reflect:** which data in your apps must survive a restart? Where does it live today?
