#!/bin/sh
# make-sample-repo.sh: creates ./hello-report, a Git repository with a (fake) password committed in report.py.
set -e
mkdir hello-report && cd hello-report && git init -q
cat > report.py <<'PY'
#!/usr/bin/env python3
"""hello-report: pretend to connect to the reports database and print a summary."""
DB_HOST = "db.lab.example"
DB_USER = "reports"
DB_PASSWORD = "LAB-ONLY-k8Zq3vT9wPx2mR7nQ4"   # TODO: move this somewhere safe

print(f"connecting to {DB_HOST} as {DB_USER} with a password of {len(DB_PASSWORD)} characters")
PY
git add report.py && git commit -qm "Add nightly report"
echo "created hello-report with one commit. The password in it is fake and lab-only."
