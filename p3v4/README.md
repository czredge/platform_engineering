# P3-V4 · TLS Certificates Without Tears

Stage 3 · Linux and Networking for Production · Lesson 35 of 99

*Expired and untrusted certificates take working sites down every day. Build a lab certificate authority, serve HTTPS with nginx, and catch expiry before your users do.*

**Video:** this lesson's video is linked from chapter P3-V4 of the [*Platform Engineering* companion book](https://payhip.com/b/azNZE).

## Goal

Issue a certificate from a lab CA, serve HTTPS, and write a check that warns 30 days before expiry.

## Before you start

Your nginx setup from P3-V3. Time: about 75 minutes, including the video.

## Files

This folder holds:

- [`WORKSHEET.md`](WORKSHEET.md)
- [`cert-expiry-check.sh`](cert-expiry-check.sh)
- [`check.py`](check.py)
- [`hello-tls.conf`](hello-tls.conf)
- [`hello.ext`](hello.ext)
- [`make-lab-ca.sh`](make-lab-ca.sh)

You create these as you work through the steps: `hello.lab.example`.

## Steps

1. Build the lab CA, with basic constraints and key usage:
```
openssl req -x509 -new -newkey rsa:3072 -nodes -days 3650 \
  -keyout ca.key -out ca.crt -subj "/CN=Lab Root CA" \
  -addext "basicConstraints=critical,CA:TRUE" \
  -addext "keyUsage=critical,keyCertSign,cRLSign"
```
2. Make the server key and signing request, then sign it for 90 days with the folder's extension file, which holds the SAN:
```
openssl req -new -newkey rsa:2048 -nodes -keyout hello.key -out hello.csr \
  -subj "/CN=hello.lab.example"
openssl x509 -req -in hello.csr -CA ca.crt -CAkey ca.key -CAcreateserial \
  -days 90 -extfile hello.ext -out hello.crt
```
The folder's `make-lab-ca.sh` runs steps 1 and 2 for you, and keeps the files in `~/pki`.
3. Install the certificate and key where the folder's nginx config expects them, make the key readable only by root, test, and reload nginx.
4. Trust the CA, then check:
```
sudo cp ca.crt /usr/local/share/ca-certificates/lab-root-ca.crt
sudo update-ca-certificates
curl -I https://hello.lab.example
```
5. Inspect the chain, and explain each line in your notes:
```
openssl s_client -connect 127.0.0.1:443 -servername hello.lab.example </dev/null 2>/dev/null | head -n 12
```
6. Run the expiry check on your certificate, then issue one valid for 20 days, install it, and make the check warn with exit code 1:
```
openssl x509 -checkend $((30*86400)) -noout -in hello.crt; echo "exit=$?"
```

## You're done when

- [ ] `curl https://hello.lab.example` works without `--cacert`, and HTTP redirects to HTTPS.
- [ ] You've explained the subject, issuer, protocol, and verify code from `s_client`.
- [ ] Your check reports OK for 90 days, and warns with exit code 1 for 20 days.

## If it doesn't work

- **`unable to get local issuer certificate`.** The machine doesn't trust the lab CA yet. Use `--cacert ca.crt`, or add it with `update-ca-certificates`.
- **Python says the CA cert has no key usage extension.** Rebuild the CA with `basicConstraints` and `keyUsage`, as in step 1.
- **`hello.lab.example` doesn't resolve.** Add `127.0.0.1 hello.lab.example` to `/etc/hosts` in the lab VM.

## About this kit

Run everything inside your practice lab VM. The CA here is for the lab only; never trust it anywhere else.
Builds on the reverse proxy lab (nginx with the `hello_app` upstream and two hello instances).

| File | What it is |
|---|---|
| `make-lab-ca.sh` | creates `~/pki/ca.crt` (lab CA) and `~/pki/hello.crt` (server certificate) |
| `hello.ext` | extensions for server certificates: key usage and subjectAltName |
| `hello-tls.conf` | nginx: HTTPS on 443 and a redirect from 80 |
| `check.py` | a tiny Python HTTPS client that trusts only `~/pki/ca.crt` |
| `cert-expiry-check.sh` | warns when a certificate expires within N days (exit 1) |
| `WORKSHEET.md` | the task, step by step |

```bash
echo "127.0.0.1 hello.lab.example" | sudo tee -a /etc/hosts
./make-lab-ca.sh
sudo mkdir -p /etc/nginx/tls && sudo cp ~/pki/hello.crt ~/pki/hello.key /etc/nginx/tls/ && sudo chmod 600 /etc/nginx/tls/hello.key
sudo cp hello-tls.conf /etc/nginx/sites-available/ && sudo ln -s /etc/nginx/sites-available/hello-tls.conf /etc/nginx/sites-enabled/
sudo nginx -t && sudo systemctl reload nginx
curl -sS --cacert ~/pki/ca.crt https://hello.lab.example
```

If nginx can't find `hello_app`, keep the `upstream hello_app { ... }` block from the reverse proxy lab (for example in `/etc/nginx/conf.d/`).
These files are examples for your practice lab. Read them before you run them, and adapt them to your setup.

## Safety

Run this lab only in your own practice lab. The names, addresses, and data are fictional. Some lessons break things on purpose: never do that on systems you don't own. The scripts are examples, not finished tools: read each one before you run it.
