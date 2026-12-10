# Worksheet: find, rotate and protect a secret

1. **Scan.** Run `./make-sample-repo.sh`, then `gitleaks git -v .` inside it. Was the password found? Add `.gitleaks.toml` and scan again. Paste the RuleID, File, Line and Commit.
2. **Move it.** Replace `report.py` with the fixed version and commit. Paste the results of `gitleaks dir .` and `gitleaks git .`. Why do they differ?
3. **History.** Paste `git log -p -S "LAB-ONLY" --oneline`. Which commits mention the password?
4. **Rotate.** `openssl rand -base64 24 | sudo tee /etc/hello-report/db-password >/dev/null && sudo chmod 600 /etc/hello-report/db-password`.
   - Paste `sudo ls -l /etc/hello-report/` and the error from `cat` as your normal user.
   - In one sentence: why is rotation the real fix, not deleting the line?
5. **Protect it.** Install `report.py` in `/opt/hello-report/` and `hello-report.service`. Start it and paste the journal line.
   - Paste the error from `sudo -u hello cat /etc/hello-report/db-password`. How does the service still read it?
   - Paste `systemctl show hello-report -p Environment -p LoadCredential`.
6. **Compare.** Install `hello-report-env.service` and run `systemctl show hello-report-env -p Environment` as your normal user. What do you see? Then remove that unit.

**Reflect:** where are secrets stored in one system you run at work? Who could read them today?
