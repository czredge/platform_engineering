# P2-V1 · Command-Line Scripting

Stage 2 · Automation and AI · Lesson 13 of 99

*Stop checking servers by hand. Write a script that reports service, disk, and network health in one run.*

**Video:** this lesson's video is linked from chapter P2-V1 of the [*Platform Engineering* companion book](https://payhip.com/b/azNZE).

## Goal

Collect service, disk, and network status in one script that reports through its exit code.

## Before you start

Your lab VM with nginx. Time: about 60 minutes, including the video.

## Files

This folder holds:

- [`lab-status.sh`](lab-status.sh)

## Steps

1. Create `lab-status.sh`, with one line per check, for example:
```
#!/usr/bin/env bash
fail=0
for svc in nginx ssh; do
  if systemctl is-active --quiet "$svc"; then echo "OK   service $svc"
  else echo "FAIL service $svc"; fail=1; fi
done
used=$(df --output=pcent / | tail -1 | tr -dc '0-9')
if [ "$used" -lt 90 ]; then echo "OK   disk / ${used}%"
else echo "FAIL disk / ${used}%"; fail=1; fi
gw=$(ip route | awk '/^default/ {print $3; exit}')
if ping -c 1 -W 2 "$gw" >/dev/null; then echo "OK   gateway $gw"
else echo "FAIL gateway $gw"; fail=1; fi
exit "$fail"
```
2. Check the syntax, make it executable, and run it:
```
bash -n lab-status.sh && chmod +x lab-status.sh
./lab-status.sh; echo "exit=$?"        # all OK, exit=0
```
3. Test the failure path: `sudo systemctl stop nginx`, run it again, and expect a `FAIL` line and `exit=1`. Then `sudo systemctl start nginx`.
4. Compare yours with the folder's `lab-status.sh`, and save yours in your Stage 1 project folder.

## You're done when

- [ ] The script prints one line per check.
- [ ] It exits 0 when everything passes, and 1 when nginx is stopped.

## If it doesn't work

- **`ssh` shows `FAIL`.** Your VM may have no SSH server. Check another service that runs, such as `cron`.
- **`Permission denied`.** Run `chmod +x lab-status.sh`, or start it with `bash lab-status.sh`.

## Safety

Run this lab only in your own practice lab. The names, addresses, and data are fictional. Some lessons break things on purpose: never do that on systems you don't own. The scripts are examples, not finished tools: read each one before you run it.
