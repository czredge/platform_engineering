# P3-V5 · DNS for Services

Stage 3 · Linux and Networking for Production · Lesson 36 of 99

*Hard-coded IP addresses turn every server move into an outage. Run an internal DNS zone, move a service to a new server with one record change, and learn the TTL and trailing-dot traps.*

**Video:** this lesson's video is linked from chapter P3-V5 of the [*Platform Engineering* companion book](https://payhip.com/b/azNZE).

## Goal

Run a local DNS server for the lab, and move a service name to a new IP with no client changes.

## Before you start

Skim P1-V6, which introduced DNS. Your lab VM, snapshotted. Time: about 75 minutes, including the video.

## Files

This folder holds:

- [`WORKSHEET.md`](WORKSHEET.md)
- [`app.py`](app.py)
- [`db.lab.example`](db.lab.example)
- [`hello-a.service`](hello-a.service)
- [`hello-b.service`](hello-b.service)
- [`named.conf.local`](named.conf.local)
- [`named.conf.options`](named.conf.options)

You create these as you work through the steps: `lab.example`.

## Steps

1. Install BIND, add the folder's zone and config, and check both:
```
sudo apt install -y bind9 bind9-dnsutils
sudo named-checkconf && sudo named-checkzone lab.example /etc/bind/db.lab.example
sudo systemctl restart named
dig @127.0.0.1 api.lab.example +noall +answer
```
2. Find and fix the trailing-dot bug in the `www` record, bump the serial, and `sudo rndc reload`.
3. Point your VM's resolver at the lab server, as the README shows, and confirm `getent hosts api.lab.example` and curl reach server-a.
4. Lower the TTL of `api` to 60, bump the serial, and reload. Then change `api` to 192.0.2.20, bump the serial, and reload again. Prove curl now reaches server-b, with no client change.
5. Add a stale line, `192.0.2.10 api.lab.example`, to `/etc/hosts`. Show that `dig` and `getent` disagree, and explain why. Remove the line.
6. Restore your normal resolver, as the README shows.

## You're done when

- [ ] `www` resolves correctly after your trailing-dot fix.
- [ ] Clients follow `api` from server-a to server-b with one record change.
- [ ] You've shown `dig` and `getent` disagreeing, and explained the stale hosts entry.

## If it doesn't work

- **Your change doesn't show up.** You forgot to bump the serial, or to reload. Check with `dig @127.0.0.1 lab.example SOA`.
- **Other names stop resolving.** The lab zone has recursion off, so the VM can only resolve `lab.example` names while it uses this server. Restore your resolver after the lab.

## About this kit

Run everything inside your practice lab VM. `lab.example` and the 192.0.2.x addresses are reserved for documentation, so nothing here touches real names.

| File | What it is |
|---|---|
| `db.lab.example` | the zone file (it contains a deliberate mistake: find it in step 2 of the worksheet) |
| `named.conf.options`, `named.conf.local` | BIND settings: answer only on 127.0.0.1, only for lab.example |
| `app.py` | the hello app, now with `HELLO_ADDR` and `HELLO_NAME` settings |
| `hello-a.service`, `hello-b.service` | server-a on 192.0.2.10 and server-b on 192.0.2.20, port 8000 |
| `WORKSHEET.md` | the task, step by step |

### Set up

```bash
sudo apt install -y bind9 bind9-dnsutils
sudo ip addr add 192.0.2.10/32 dev lo && sudo ip addr add 192.0.2.20/32 dev lo   # not persistent: repeat after a reboot
sudo cp app.py /opt/hello/app.py
sudo cp hello-a.service hello-b.service /etc/systemd/system/ && sudo systemctl daemon-reload && sudo systemctl enable --now hello-a hello-b
sudo cp named.conf.options named.conf.local db.lab.example /etc/bind/
sudo named-checkconf && sudo named-checkzone lab.example /etc/bind/db.lab.example && sudo systemctl restart named
dig @127.0.0.1 api.lab.example +noall +answer
```

To use the lab server for every lookup, point `/etc/resolv.conf` at `127.0.0.1` (keep a copy of the original, and restore it after the lab:
this server only knows `lab.example`). On systems with systemd-resolved, use `resolvectl dns` instead.

These files are examples for your practice lab. Read them before you run them, and adapt them to your setup.

## Safety

Run this lab only in your own practice lab. The names, addresses, and data are fictional. Some lessons break things on purpose: never do that on systems you don't own. The scripts are examples, not finished tools: read each one before you run it.
