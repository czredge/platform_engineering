# Worksheet: move settings out, change them safely

1. **Config and Secret.** Apply the ConfigMap, create the Secret, apply the Deployment. Paste the curl answer and the `loaded secret` log line.
2. **Base64.** Paste the Secret's `data` value and the length after `base64 -d`. Who in your cluster can run `kubectl get secret`? (`kubectl auth can-i get secrets --as=<user>`)
3. **The change that didn't apply.** Patch `GREETING`, wait a minute, curl. Paste the answer and explain it. Then `kubectl rollout restart` and curl again.
4. **Versioned config.** Apply `hello-config-v2.yaml`, point the Deployment at it, and curl. Try to edit it. Paste the error.
5. **Roll back.** `kubectl rollout undo deployment/hello`, curl, and paste kubectl's warning. What's the better way to roll back?

**Reflect:** which settings in one of your apps at work are baked into the image today?
