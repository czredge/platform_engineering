# Worksheet: make Git the only way in

1. **Install.** Install Argo CD from the pinned kustomization. Paste `kubectl -n argocd get pods`.
2. **First app.** Push `hello-deploy/` to your Git server and apply an Application for it (no `selfHeal` yet). Paste `argocd app get hello`.
3. **Change through Git.** Change `replicas` in Git, commit, push. How long until the cluster matched? Add a webhook and measure again.
4. **Drift.** Run `kubectl scale` on the Deployment. Paste `argocd app diff hello`. What does Argo CD do about it?
5. **Self-heal.** Turn on `selfHeal`. Scale it again and delete the Service. How long until both were back? What happened to the pods in between?
6. **Lock the door.** Bind your team to the `view` role in the app's namespace. Prove a team member can read but not scale.
7. **App-of-apps.** Move your Applications into `cluster-config/apps/` and apply only `root.yaml`. Paste `kubectl -n argocd get applications`.
8. **Roll back.** Push a bad image, watch the rollout stall, then `git revert` it. Paste `git log --oneline -3`.

**Reflect:** at work, who can change production today without leaving a record? What would it take to make Git the only way?
