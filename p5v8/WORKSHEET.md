# Worksheet: Git to production

1. **Lay out the repos.** App repo, deployment repo (base + staging + production), cluster-config (Applications + policies). Apply only `root.yaml` by hand.
2. **Release.** Merge a small, tested change to the app. Paste the release job's output: the digest and the staging pull request it opened.
3. **Gate.** Run the gate on that pull request. Look at the diff: is it one line? If not, why not?
4. **Staging.** Merge it. How long until staging runs the new version? Check `/version`.
5. **Promote.** Copy the digest to production in a pull request. Run the gate. Merge.
6. **Accept.** Run `verify-stage5.sh`. Then break three things on purpose (wrong key, a policy in Warn, repeated drift) and confirm the right checks fail.
7. **Notes.** What does each gate stop? What could still reach production without being caught?
