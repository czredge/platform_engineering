# P3-V1 · Managing Services with systemd

Stage 3 · Linux and Networking for Production · Lesson 32 of 99

*Your app runs fine until the process dies, the terminal closes, or the server reboots. systemd keeps services running, restarts them when they crash, and tells you when they won't.*

**Video:** this lesson's video is linked from chapter P3-V1 of the [*Platform Engineering* companion book](https://payhip.com/b/azNZE).

## Goal

Make a small web app survive failure as a systemd service, and find a crash's cause in the journal.

## Before you start

Skim P1-V3, which introduced services and unit files. Your lab VM, snapshotted. Time: about 75 minutes, including the video.

## Files

This folder holds:

- [`WORKSHEET.md`](WORKSHEET.md)
- [`app.py`](app.py)
- [`hello-check.service`](hello-check.service)
- [`hello-check.sh`](hello-check.sh)
- [`hello-check.timer`](hello-check.timer)
- [`hello.service`](hello.service)

## Steps

1. Create the service user, and install the app and unit:
```
sudo useradd --system --no-create-home --shell /usr/sbin/nologin hello
sudo cp hello.service /etc/systemd/system/
sudo systemctl daemon-reload
sudo systemctl enable --now hello
systemctl status hello
```
2. Crash it, and watch it come back with a new PID:
```
sudo kill -9 "$(systemctl show -p MainPID --value hello)"
sleep 3; systemctl show -p MainPID --value hello
```
3. Stop it with a plain `kill`, and explain in your notes why it stays down. Then add a drop-in with `Restart=always` (`sudo systemctl edit hello`), and try again.
4. Add the start limit drop-in above, break the config as the README shows, and confirm the service ends up in `systemctl --failed`.
5. Find the cause: `sudo journalctl -u hello -b --no-pager | tail -20`. Fix it, then `sudo systemctl reset-failed hello` and start it again.
6. Install the timer from the folder, and check `systemctl list-timers` and the journal for "hello OK".
7. Reboot (`sudo reboot`), and confirm `hello` is active again.

## You're done when

- [ ] `kill -9` gets a new PID within seconds, and you've explained why a plain `kill` doesn't.
- [ ] A crash loop ends in `failed`, and you've found the cause in the journal.
- [ ] The service and its timer are running again after a reboot.

## If it doesn't work

- **`journalctl` says "No entries".** Your account can't read system logs. Use `sudo`, or add yourself to the `systemd-journal` group.
- **The crash loop never reaches `failed`.** `RestartSec` keeps it under the default limit. Add your own `StartLimitIntervalSec` and `StartLimitBurst`.
- **Your changes to the unit don't apply.** Run `sudo systemctl daemon-reload` after every edit, then restart the service.

## About this kit

Run everything inside your practice lab VM (any recent Ubuntu or Debian with systemd). All names are fictional.

### Files

| File | What it is |
|---|---|
| `app.py` | `hello`, a tiny web app on port 8000 that answers with its process ID |
| `hello.service` | the unit file for `hello` |
| `hello-check.sh` | one health check: is `hello` answering? |
| `hello-check.service`, `hello-check.timer` | run the health check every minute |
| `WORKSHEET.md` | the task, step by step, with space for your evidence |

### Set up

```bash
sudo useradd --system --no-create-home --shell /usr/sbin/nologin hello
sudo mkdir -p /opt/hello && sudo cp app.py /opt/hello/
sudo install -m 755 hello-check.sh /usr/local/bin/hello-check.sh
sudo cp hello.service /etc/systemd/system/
sudo systemctl daemon-reload
sudo systemctl enable --now hello
systemctl status hello
curl -s localhost:8000
```

If `curl localhost` fails but `curl 127.0.0.1:8000` works, your VM has no IPv6. Use 127.0.0.1.

### Clean up

```bash
sudo systemctl disable --now hello hello-check.timer
sudo rm -r /etc/systemd/system/hello.service /etc/systemd/system/hello.service.d \
  /etc/systemd/system/hello-check.service /etc/systemd/system/hello-check.timer /opt/hello /usr/local/bin/hello-check.sh
sudo systemctl daemon-reload && sudo userdel hello
```

These files are examples for your practice lab. Read them before you run them, and adapt them to your setup.

## Safety

Run this lab only in your own practice lab. The names, addresses, and data are fictional. Some lessons break things on purpose: never do that on systems you don't own. The scripts are examples, not finished tools: read each one before you run it.
