# Stage 2 projects: brief and hand-in checklist

Two projects, one hand-in. Lab systems, fictional and synthetic data only. No real keys, passwords, or production identifiers anywhere in the repository.

---

## Project 1: a repeatable configuration change through Git and a validation pipeline

**Goal:** make one real configuration change to your lab server the way a team would: in Git, reviewed, validated automatically, applied by automation, verified, and reversible.

Choose your own change. Examples: an SSH hardening drop-in, a firewall rule set, an nginx security-header config, a log-rotation policy, a cron job deployed with a script from Stage 2.

### Requirements

- [ ] **Git:** the change lives in a repository; work happens on a branch and merges through a pull request with a review (even a self-review checklist).
- [ ] **Validation pipeline:** CI runs on every pull request, for example `ansible-playbook --syntax-check`, `ansible-lint`, `shellcheck`, `actionlint`, `tofu validate`, and a check of the configuration file itself (`sshd -t -f`, `nginx -t -c`). A broken change must fail CI before it reaches `main`. Prove it with a deliberately broken branch.
- [ ] **Idempotency:** running the automation twice in a row makes no changes the second time. Show both runs.
- [ ] **Error handling:** an invalid change is rejected without damaging the running system (for example Ansible `validate:`, `set -euo pipefail`, checks before writes). Show it.
- [ ] **Verification:** prove the effective state, not just the file (for example `sshd -T`, `nginx -T`, `ufw status verbose`, `curl -I`).
- [ ] **Rollback:** a documented, tested way back to the previous state, and proof that it worked.

### Reference evidence (real output from the production lab, Ubuntu 24.04, ansible-core 2.21)

The example is in `stage2-p1-example.zip`: `ssh-hardening.yml`, `rollback.yml`, `files/20-stage2.conf`, and `.github/workflows/validate.yml`. It installs `/etc/ssh/sshd_config.d/20-stage2.conf` with `PermitRootLogin no`, `PasswordAuthentication no` and `MaxAuthTries 3`, validated with `sshd -t -f %s` before the file is put in place. Both playbooks pass `ansible-lint` (production profile); the workflow passes `actionlint`.

| Requirement | Command | Evidence |
|---|---|---|
| Idempotency | `ansible-playbook ssh-hardening.yml` (twice) | run 1: `ok=3 changed=1 failed=0`; run 2: `ok=2 changed=0 failed=0` |
| CI catches it | `sshd -t -f files/20-stage2.conf` on a branch with `PermitRootLogin maybe` | `line 2: unsupported option "maybe".`, exit 255 |
| Error handling | `ansible-playbook ssh-hardening.yml` on that branch | `failed to validate`, `failed=1`; file on disk still `PermitRootLogin no` |
| Verification | `sudo sshd -T \| grep -E '^(permitrootlogin\|passwordauthentication\|maxauthtries)'` | `permitrootlogin no`, `passwordauthentication no`, `maxauthtries 3` |
| Rollback | `ansible-playbook rollback.yml`, then `sshd -T` | `changed=1`; defaults back: `permitrootlogin without-password`, `passwordauthentication yes`, `maxauthtries 6` |

**Watch out:** `ansible-playbook --check` does not run the `validate:` command. On the broken branch, check mode reported `ok=2 changed=1 failed=0 skipped=1`. That's why CI validates the file directly.

On a real lab VM, add a handler that reloads sshd (`systemctl reload ssh`) after a change, and keep a second SSH session open while testing SSH changes so a mistake can't lock you out. Take a VM snapshot first.

---

## Project 2: an assistant for synthetic server logs

**Goal:** a tool that reads synthetic server logs, summarizes the issues, points to the supporting evidence, and suggests troubleshooting steps. A person verifies its conclusions before anything is acted on.

### Requirements

- [ ] **Input:** a synthetic log file you generate or write, containing at least three issues whose causes you know (for example a port conflict, a full disk, a brute-force attempt), plus normal noise.
- [ ] **Summary:** a short list of issues, most important first.
- [ ] **Evidence:** for each issue, the exact log lines (with line numbers) that support it. No evidence, no issue.
- [ ] **Troubleshooting steps:** specific, read-only checks a person can run next. No changes are made by the tool.
- [ ] **Structured output:** JSON validated against a schema (P2-V14), so it can be checked automatically.
- [ ] **Guardrails:** read-only tools with allowlists if it calls any (P2-V16); log text treated as untrusted (P2-V17). Include at least one injected line in your test logs and show what happened.
- [ ] **Verification before acting:** for each conclusion, record whether you confirmed it, how, and the result.
- [ ] **Evaluation:** compare against the known issues (P2-V18): found, missed, false issues, evidence correct, and run it at least five times to check consistency.

If you don't have API access, build the pipeline with a mock or rule-based stand-in, label it clearly, and document what you would measure with a real model.

### Output shape (example)

```json
{"issues": [
  {"rank": 1,
   "summary": "nginx can't start: port 80 already in use",
   "evidence_lines": [118, 119],
   "confidence": "high",
   "next_steps": ["sudo ss -ltnp 'sport = :80'", "systemctl status nginx"]}
]}
```

### Verification log (fill in)

| # | AI conclusion | Evidence it cited | How I checked | Result | Action taken |
|---|---|---|---|---|---|
| 1 | | | | confirmed / wrong / unsure | |

---

## Hand-in (both projects)

- [ ] Source code
- [ ] README: what it does, how to run it, how to roll it back, requirements, known limitations
- [ ] Sample inputs and outputs
- [ ] Validation results: CI runs, idempotency, verification, rollback, evaluation numbers
- [ ] **Explanation of incorrect or uncertain AI outputs:** what was wrong or uncertain, how you found out, why it probably happened, and what you changed
- [ ] No secrets, real data, or production identifiers (check `git log -p` too)

### Explaining incorrect or uncertain AI outputs (template)

| What the AI said | What was actually true | How I found out | Likely reason | What I changed |
|---|---|---|---|---|
| | | | | |

---

## Assessment

| Question | What it looks like |
|---|---|
| **Understanding** | You can explain the system and why you built it this way. |
| **Implementation** | It meets the requirements above. |
| **Verification** | There's evidence it worked, and realistic failures were handled. |
| **Troubleshooting** | Faults were investigated methodically, with notes. |
| **Communication** | Someone else could reproduce and operate it from your README. |
| **Judgment** | Risks, costs, assumptions, and limitations are stated, including where the AI can't be trusted. |
