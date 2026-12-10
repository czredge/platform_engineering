# P1-V12 · Stage 1 Project: Build, Break, Restore

Stage 1 · Systems Foundations · Lesson 12 of 99

*Your first portfolio project. Build a small web service, break it on purpose, and restore it, with the diagrams and evidence an employer wants to see.*

**Video:** this lesson's video is linked from chapter P1-V12 of the [*Platform Engineering* companion book](https://payhip.com/b/azNZE).

## Goal

Build a small lab, install an application, document its dependencies, introduce a controlled failure, and restore normal operation, with the outage measured from the user's side.

## Before you start

Your lab VM from P1-V4, and your notes from P1-V5, P1-V7, and P1-V8. Time: about 4 to 6 hours.

## Files

This folder holds:

- [`project-README-template.md`](project-README-template.md)
- [`rubric.md`](rubric.md)

## Steps

#### Build (on the P1-V4 lab, Ubuntu Server 24.04 with nginx)
```
sudo mkdir -p /backup
echo "127.0.0.1 lab-web" | sudo tee -a /etc/hosts
echo "<h1>lab-web: Stage 1 project</h1>" | sudo tee /var/www/html/index.html
sudo groupadd webteam
sudo chgrp -R webteam /var/www/html && sudo chmod -R g+w /var/www/html
sudo tar -czf /backup/site.tar.gz -C /var/www html
sha256sum /var/www/html/* | tee ~/site-hashes.txt
curl -I http://lab-web          # HTTP/1.1 200 OK
```
Then power off and take a snapshot called `project-baseline`.

#### Break and restore
1. In a second terminal, start a probe that records the status code once a second:
```
while true; do
  echo "$(date +%T) $(curl -s -o /dev/null -w '%{http_code}' http://lab-web)"
  sleep 1
done | tee ~/probe.log
```
2. Write down the fault you'll introduce, then introduce it, and troubleshoot up the P1-V7 ladder, recording each check.
3. Restore by fixing the cause, restoring from `/backup`, or rolling back the snapshot. Note which you chose, and why.
4. Verify: `sudo nginx -t`, `systemctl is-active nginx`, a 200 from `curl -I http://lab-web`, and `sha256sum -c ~/site-hashes.txt`.
5. Stop the probe with **Ctrl+C**, and count the failed seconds: `grep -vc ' 200$' ~/probe.log`. That's your outage as users saw it.

#### Deliverables

| Deliverable | What it contains |
|---|---|
| Architecture diagram | VM, network, nginx, files on disk, and the path of a request |
| Build notes | Every command in order: what it does, and what you saw |
| Recovery evidence | Commands, output, the probe log, and the outage in seconds |
| Troubleshooting explanation | Symptom, checks, cause, fix, and verification |

Put everything in one folder, with a `README.md` that explains what's inside. Use fictional names and lab addresses only, and no passwords or keys.

## You're done when

- [ ] All four deliverables are in one folder, with a README.
- [ ] Your recovery is verified with hashes, and the outage is measured from the probe log.
- [ ] You've scored yourself against the rubric, and fixed anything below 2.

## If it doesn't work

- **`tar` says it can't open the archive.** Check that `/backup` exists and that you used `sudo`.
- **`groupadd: group 'webteam' already exists`.** You kept it from P1-V8. That's fine; carry on with the next line.
- **The probe shows `000`.** curl couldn't connect at all. That's part of the outage; count it too.

## Safety

Run this lab only in your own practice lab. The names, addresses, and data are fictional. Some lessons break things on purpose: never do that on systems you don't own. The scripts are examples, not finished tools: read each one before you run it.
