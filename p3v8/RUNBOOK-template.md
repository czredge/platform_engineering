# Runbook: hello (fill in for your build)

## What it is
One paragraph and the architecture diagram. Who owns it, and who uses it.

## Daily checks
- `./verify-stage3.sh` — all PASS.

## Common tasks
| Task | Commands | How you know it worked |
|---|---|---|
| Restart one instance | | |
| Reload nginx after a config change | `sudo nginx -t && sudo systemctl reload nginx` | |
| Renew the certificate | | |
| Rotate the database password | | |
| Add space to the data volume | | |

## When a check fails
| Check | Likely causes | First commands |
|---|---|---|
| instance not active | | `systemctl status`, `journalctl -u` |
| HTTPS fails | | |
| certificate < 30 days | | |
| volume not mounted | | `findmnt /srv/data`, `/etc/fstab` |
| headroom over 80% | | `df -h`, `df -i`, `du -sh` |
