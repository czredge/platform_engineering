# P3-V3 · Reverse Proxies and Load Balancing

Stage 3 · Linux and Networking for Production · Lesson 34 of 99

*Users should never notice when one server dies. Put nginx in front of two app instances, watch it share the traffic, and watch it keep answering when one of them stops.*

**Video:** this lesson's video is linked from chapter P3-V3 of the [*Platform Engineering* companion book](https://payhip.com/b/azNZE).

## Goal

Put nginx in front of two app instances, and show traffic moving when one stops.

## Before you start

Your `hello` service from P3-V1, and nginx. Time: about 60 minutes, including the video.

## Files

This folder holds:

- [`WORKSHEET.md`](WORKSHEET.md)
- [`app.py`](app.py)
- [`hello-lb.conf`](hello-lb.conf)
- [`hello@.service`](hello@.service)

## Steps

1. Install the template unit and start two instances:
```
sudo cp hello@.service /etc/systemd/system/ && sudo systemctl daemon-reload
sudo systemctl enable --now hello@8001 hello@8002
```
2. Install the nginx config, test it, and reload. If the test fails on `[::]:80`, remove the default site, as the lesson did:
```
sudo cp hello-lb.conf /etc/nginx/conf.d/
sudo rm -f /etc/nginx/sites-enabled/default
sudo nginx -t && sudo systemctl reload nginx
```
3. Send requests, and see which instance answers:
```
for i in 1 2 3 4; do curl -s -H "Host: hello.lab.example" http://127.0.0.1/; echo; done
```
4. Stop one instance while you send requests (`sudo systemctl stop hello@8002`), and prove every answer is still a 200.
5. Find the line that shows the failover: `sudo tail -n 5 /var/log/nginx/error.log`.
6. Add `ip_hash;` to the upstream, reload, wait a few seconds, and send requests again. Write one sentence on when you'd need sticky sessions.

## You're done when

- [ ] Both instances answer through nginx, and every request still gets 200 with one stopped.
- [ ] You've found the "connection refused" line in the error log.
- [ ] You've explained when sticky sessions are needed, and how to avoid them.

## If it doesn't work

- **`nginx -t` fails on `[::]:80`.** Your VM has no IPv6 and the default site listens on it. Remove the default site, or its IPv6 `listen` line.
- **You get the nginx welcome page, not `hello`.** The request didn't match your `server_name`. Send the `Host` header, as in step 3.
- **Answers don't alternate strictly.** Expected: each nginx worker keeps its own round-robin counter.

## About this kit

Run everything inside your practice lab VM. All names are fictional (`hello.lab.example`).

| File | What it is |
|---|---|
| `app.py` | `hello`, a tiny web app that answers with its process ID (port from `HELLO_PORT`) |
| `hello@.service` | a template unit: `hello@8001` runs the app on port 8001 |
| `hello-lb.conf` | nginx: an upstream with both instances, and a server block that proxies to it |
| `WORKSHEET.md` | the task, step by step, with space for your evidence |

### Set up

```bash
sudo apt install -y nginx
sudo useradd --system --no-create-home --shell /usr/sbin/nologin hello   # skip if it exists
sudo mkdir -p /opt/hello && sudo cp app.py /opt/hello/
sudo cp hello@.service /etc/systemd/system/ && sudo systemctl daemon-reload
sudo systemctl enable --now hello@8001 hello@8002
sudo cp hello-lb.conf /etc/nginx/sites-available/
sudo ln -s /etc/nginx/sites-available/hello-lb.conf /etc/nginx/sites-enabled/
sudo rm /etc/nginx/sites-enabled/default     # the default site also listens on port 80
sudo nginx -t && sudo systemctl reload nginx
URL='-H Host:hello.lab.example 127.0.0.1'
for i in 1 2 3 4; do curl -s $URL; done
```

These files are examples for your practice lab. Read them before you run them, and adapt them to your setup.

## Safety

Run this lab only in your own practice lab. The names, addresses, and data are fictional. Some lessons break things on purpose: never do that on systems you don't own. The scripts are examples, not finished tools: read each one before you run it.
