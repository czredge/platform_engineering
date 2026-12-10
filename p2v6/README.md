# P2-V6 · Configuration Management

Stage 2 · Automation and AI · Lesson 18 of 99

*Fixing servers one by one doesn't scale. Describe the state you want once, apply it, and verify it really happened.*

**Video:** this lesson's video is linked from chapter P2-V6 of the [*Platform Engineering* companion book](https://payhip.com/b/azNZE).

## Goal

Apply and verify a server configuration with Ansible, then detect and fix drift.

## Before you start

Your lab VM and repository. Take a snapshot first. Time: about 60 minutes, including the video.

## Files

This folder holds:

- [`inventory.ini`](inventory.ini)
- [`site.yml`](site.yml)

## Steps

1. Install Ansible: `sudo apt install -y ansible`.
2. Create `inventory.ini` with one line: `lab-web ansible_connection=local`. Copy the folder's `site.yml`.
3. Run it twice:
```
ansible-playbook -i inventory.ini site.yml -K        # run 1: changed=4
ansible-playbook -i inventory.ini site.yml -K        # run 2: changed=0
```
4. Create drift: edit `/var/www/html/index.html` by hand.
5. Find it without changing anything: `ansible-playbook -i inventory.ini site.yml -K --check --diff`. The diff shows your edit.
6. Fix it with a normal run (`changed=1`), and prove it with `curl http://localhost`.
7. Commit the inventory and playbook.

## You're done when

- [ ] You've recorded `changed=4`, then `changed=0`.
- [ ] `--check --diff` showed the drift, and a normal run fixed it.

## If it doesn't work

- **Missing sudo password.** Add `-K` so Ansible asks for your sudo password.
- **Run 2 still shows changes.** Something else changed those files between runs, such as your Stage 1 permission tests. Find out what, and run again.

## Safety

Run this lab only in your own practice lab. The names, addresses, and data are fictional. Some lessons break things on purpose: never do that on systems you don't own. The scripts are examples, not finished tools: read each one before you run it.
