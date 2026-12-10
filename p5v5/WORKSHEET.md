# Worksheet: refactor without breaking anything

1. **Start flat.** Apply `before/main.tf` with local state. Count the copied blocks. What changes when a fourth team arrives?
2. **Make a module.** Move the namespace and quota into `modules/team-namespace` and call it with `for_each`. Run `tofu plan` *before* adding `moved` blocks. Paste the Plan line.
3. **Move, don't destroy.** Add `moved` blocks until the plan says `0 to add, 0 to change, 0 to destroy`.
4. **Share the state.** Add the S3 backend with `use_lockfile = true` and run `tofu init -migrate-state`. Paste `tofu state list`.
5. **Collide.** Start an apply and leave it at the approval prompt. In a second terminal, run another apply. Paste the lock error.
6. **Plan in the pull request.** Open a pull request that adds a team and get the plan posted as a comment by CI. Paste the comment.
7. **Find drift.** Change a quota with kubectl, then run `tofu plan -detailed-exitcode`. What exit code? How would you run this every night?

**Reflect:** which of your infrastructure today lives in one person's state file, or in nobody's?
