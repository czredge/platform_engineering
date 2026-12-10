# P1-V4 · Build Your Practice Lab

Stage 1 · Systems Foundations · Lesson 4 of 99

*Every platform skill needs a safe place to practice. Build a free virtual lab, snapshot it, and prove you can restore it.*

**Video:** this lesson's video is linked from chapter P1-V4 of the [*Platform Engineering* companion book](https://payhip.com/b/azNZE).

## Goal

Create a VM, take a recovery snapshot, and test restoration.

## Before you start

A computer with virtualization enabled, about 60 GB of free disk space, and enough memory to give the VM 12 GB (8 GB at the least). Time: about 90 minutes, mostly waiting for installs.

## Files

This lab needs no files from this folder: you work with your own system and the commands below.

You'll clone it from inside the VM once the VM exists.

## Steps

#### Build
1. Install VirtualBox, and download the Ubuntu Server 24.04 LTS installer (ISO).
2. Create a VM called `lab-vm`: Linux, Ubuntu (64-bit), 4 CPUs, 12288 MB memory, a 60 GB dynamically allocated disk, network NAT. (Minimum: 2 CPUs, 8192 MB, 40 GB.)
3. Attach the ISO and install Ubuntu Server with the default options.
4. Log in, then update, and install nginx and Git:
```
sudo apt update && sudo apt full-upgrade -y
sudo apt install -y nginx git
curl -I http://localhost
```
Expect `HTTP/1.1 200 OK`.
5. Shut down with `sudo poweroff`. In VirtualBox, choose **Take Snapshot** and name it `clean-install`. From your computer's command line: `VBoxManage snapshot lab-vm take clean-install`.

#### Break
6. Start the VM, then:
```
sudo systemctl stop nginx
sudo rm /etc/nginx/nginx.conf
sudo systemctl start nginx
```
The start fails. `systemctl status nginx` shows `failed`.

#### Restore and verify
7. Power off. Restore `clean-install` from the snapshot list, or run `VBoxManage snapshot lab-vm restore clean-install`. The VM must be off.
8. Start the VM and collect evidence:
```
systemctl is-active nginx             # active
ls -l /etc/nginx/nginx.conf           # the file is back
curl -I http://localhost              # HTTP/1.1 200 OK
```

## You're done when

- [ ] Your VM matches the settings above, and you've recorded them.
- [ ] A snapshot called `clean-install` exists.
- [ ] You have evidence that nginx failed after the break, and works after the restore.

## If it doesn't work

- **VirtualBox says VT-x/AMD-V is not available.** Enable virtualization in your computer's firmware (BIOS/UEFI) settings.
- **Restore is greyed out.** The VM is still running. Power it off first.
- **You use an Apple Silicon Mac.** Check VirtualBox's current support, or use UTM with the ARM64 Ubuntu Server image. The commands inside the VM are the same.

## Safety

Run this lab only in your own practice lab. The names, addresses, and data are fictional. Some lessons break things on purpose: never do that on systems you don't own. The scripts are examples, not finished tools: read each one before you run it.
