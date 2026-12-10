# Worksheet: build once, promote the digest

1. **Build once.** Build hello tagged with your commit (`git rev-parse --short HEAD`) and push it. Paste the digest.
2. **Dev.** `helm upgrade hello-dev ... --set image.digest=<digest>`. Paste the app's answer.
3. **Rebuild.** Build the same commit again with `--no-cache` and push it under another tag. Is the digest the same? Why does that matter?
4. **Promote.** Deploy the *first* digest to prod. Paste the `imageID` of a pod in each namespace.
5. **Approval.** Describe (or set up on GitHub) the approval for production: who approves, and what do they check first?

**Reflect:** what's different between dev and prod in your work environments today, besides the settings?
