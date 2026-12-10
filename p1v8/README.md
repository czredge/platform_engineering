# P1-V8 · Identity Fundamentals

Stage 1 · Systems Foundations · Lesson 8 of 99

*Most breaches start with an account, not an exploit. Create users and groups, then verify each one can do only what it should.*

**Video:** this lesson's video is linked from chapter P1-V8 of the [*Platform Engineering* companion book](https://payhip.com/b/azNZE).

## Goal

Create accounts, and prove that each one has exactly the access intended.

## Before you start

Your lab VM. Take a snapshot first. Time: about 45 minutes, including the video.

## Files

You create these as you work through the steps: `auth.log`.

## Steps

1. Create a group and two users. Only bob joins the group:
```
sudo groupadd webteam
sudo useradd -m -s /bin/bash bob
sudo useradd -m -s /bin/bash carol
sudo usermod -aG webteam bob
id bob               # groups include webteam
id carol             # no webteam
```
2. Create a folder that only the group can write to:
```
sudo mkdir -p /srv/site
sudo chown root:webteam /srv/site
sudo chmod 770 /srv/site
ls -ld /srv/site    # drwxrwx--- root webteam
```
3. Test as each user:
```
$ sudo -u bob touch /srv/site/bob.txt
$ sudo -u carol touch /srv/site/carol.txt
touch: cannot touch '/srv/site/carol.txt': Permission denied
```
4. Find your sudo commands in the log: `sudo grep 'sudo:' /var/log/auth.log | tail -5`. If there's no `auth.log`, use `journalctl _COMM=sudo`.
5. Clean up: `sudo userdel -r bob`, `sudo userdel -r carol`, `sudo groupdel webteam`, and `sudo rm -r /srv/site`. Or restore your snapshot.

## You're done when

- [ ] bob can write to `/srv/site`, and carol is denied.
- [ ] You've recorded each command and its result.
- [ ] You've found your own sudo commands in the log.

## If it doesn't work

- **bob is denied too.** Check `id bob`. A user already logged in must log out and back in for a new group to apply; `sudo -u` starts a fresh session, so it works at once.
- **New files don't belong to the group.** That's expected with `chmod 770`. `chmod 2770` makes new files inherit the folder's group.

## Safety

Run this lab only in your own practice lab. The names, addresses, and data are fictional. Some lessons break things on purpose: never do that on systems you don't own. The scripts are examples, not finished tools: read each one before you run it.
