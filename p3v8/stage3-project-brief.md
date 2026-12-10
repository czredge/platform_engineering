# Stage 3 project: a production-ready service on one VM

**Scenario (fictional).** A small team runs `hello`, an internal web app, on a single Linux VM. Today it's started by hand, answers on plain HTTP by IP address, keeps uploads on the system disk and has a database password in its code. Make it production-ready.

## Requirements

1. **Services:** two instances of the app, managed by systemd, running as their own user, restarting on failure, with start limits.
2. **Proxy:** nginx in front of both instances; users never notice one instance failing.
3. **Name and TLS:** the service is reached as `hello.lab.example` from the lab DNS server, over HTTPS with a certificate from the lab CA; HTTP redirects to HTTPS.
4. **Storage:** app data on a separate volume that is mounted at boot; uploads in S3-compatible object storage with an app-only key.
5. **Secrets:** no secret in code or Git; the database password is a root-only file handed to the service with `LoadCredential=`.
6. **Watching:** a timer checks certificate expiry (30 days) and disk headroom (space and inodes, 80%).

## Deliverables

- An architecture diagram (one page).
- Your unit files, nginx config, zone file and scripts, in a Git repository with no secrets.
- `verify-stage3.sh` output: all checks passing, **after a reboot**.
- Failover evidence: requests during an instance stop.
- A runbook: how to start, stop, check, renew the certificate, rotate the password, and what to do when each check fails.

## How it is judged

- Survives an instance failure and a reboot (the acceptance script passes after both).
- No secret in the repository or its history (or, if one was there, it has been rotated).
- A peer who has never seen your build can follow the runbook to fix a failing check.
- You can explain each design choice in one sentence.
