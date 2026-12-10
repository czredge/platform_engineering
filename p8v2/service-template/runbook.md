# Runbook: $REPO_NAME

**Owner:** see `catalog-info.yaml`. **Namespace:** `$REPO_NAME`.

1. Is it up? `kubectl -n $REPO_NAME get pods` and `curl -s https://$REPO_NAME.lab.example/healthz`
2. What changed? `kubectl -n $REPO_NAME rollout history deploy/$REPO_NAME`; roll back with `kubectl -n $REPO_NAME rollout undo deploy/$REPO_NAME`, then revert the pull request.
3. Logs: `{k8s_namespace_name="$REPO_NAME"}` in Loki.
