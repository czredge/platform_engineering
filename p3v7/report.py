#!/usr/bin/env python3
"""hello-report: pretend to connect to the reports database and print a summary.
The password comes from systemd (LoadCredential=) or, for local tests, from the DB_PASSWORD_FILE path."""
import os

DB_HOST = "db.lab.example"
DB_USER = "reports"

def db_password():
    cred_dir = os.environ.get("CREDENTIALS_DIRECTORY")
    path = os.path.join(cred_dir, "db-password") if cred_dir else os.environ["DB_PASSWORD_FILE"]
    with open(path) as f:
        return f.read().strip()

pw = db_password()
print(f"connecting to {DB_HOST} as {DB_USER} with a password of {len(pw)} characters")
