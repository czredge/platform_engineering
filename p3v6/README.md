# P3-V6 · Storage for Platforms

Stage 3 · Linux and Networking for Production · Lesson 37 of 99

*Full disks are one of the most common outages, and they're almost always predictable. Separate app data from the system, run S3-compatible object storage, and alert on space and inodes before they run out.*

**Video:** this lesson's video is linked from chapter P3-V6 of the [*Platform Engineering* companion book](https://payhip.com/b/azNZE).

## Goal

Run S3-compatible object storage, store application uploads in a bucket, and measure free-space headroom.

## Before you start

Your lab VM, snapshotted. Time: about 75 minutes, including the video.

## Files

This folder holds:

- [`WORKSHEET.md`](WORKSHEET.md)
- [`aws-config`](aws-config)
- [`aws-credentials`](aws-credentials)
- [`check-headroom.sh`](check-headroom.sh)
- [`object-store.service`](object-store.service)
- [`s3.json`](s3.json)

## Steps

1. Create and mount a small data volume, with few inodes on purpose:
```
sudo truncate -s 1G /var/lib/data.img
sudo mkfs.ext4 -N 4096 /var/lib/data.img
sudo mkdir -p /srv/data && sudo mount -o loop /var/lib/data.img /srv/data
df -h /srv/data; df -i /srv/data
```
2. Install the object store as a service, as the README shows, and confirm its unit has `RequiresMountsFor=/srv/data`.
3. As the admin identity, create the `uploads` bucket. As the app identity, upload and list files, then show that creating a bucket and reading another bucket are denied.
4. Run `check-headroom` (OK), then fill the volume with one large file and run it again (WARNING, exit 1). Delete the file.
5. Create small files until it fails, and show `df -h` and `df -i` side by side. Then upload one more object through the S3 API, and note whether it works.

## You're done when

- [ ] Uploads land in the bucket with the app's own key, and its forbidden actions are denied.
- [ ] Your check warns on space, and on inodes.
- [ ] You've explained "No space left on device" with space still free.

## If it doesn't work

- **The AWS CLI can't reach the object store.** Set `endpoint_url` for the profile in `~/.aws/config`, as the README shows.
- **The service starts before the volume is mounted.** Add `RequiresMountsFor=/srv/data` to the unit, and `daemon-reload`.

## About this kit

Run everything inside your practice lab VM. The access keys in this kit are fake and for the lab only.

| File | What it is |
|---|---|
| `object-store.service` | runs an S3-compatible object store (SeaweedFS) on `/srv/data`, as its own user |
| `s3.json` | two identities: `lab-admin` (everything) and `hello-app` (only the `uploads` bucket) |
| `aws-config`, `aws-credentials` | AWS CLI profiles for both identities, pointing at `http://127.0.0.1:8333` |
| `check-headroom.sh` | warns when space **or** inodes pass a limit (default 80%) |
| `WORKSHEET.md` | the task, step by step |

### Set up

```bash
# 1. a separate data volume (a 1 GB image file, so no spare disk is needed)
sudo truncate -s 1G /var/lib/data-disk.img
sudo mkfs.ext4 -q -N 4096 -L data /var/lib/data-disk.img      # few inodes, on purpose
sudo mkdir -p /srv/data && sudo mount -o loop /var/lib/data-disk.img /srv/data
# 2. the object store: download the SeaweedFS "weed" binary for your platform from its GitHub releases page
sudo install -m 755 weed /usr/local/bin/weed
sudo useradd --system --no-create-home --shell /usr/sbin/nologin objstore
sudo mkdir -p /srv/data/objects /etc/objstore && sudo chown objstore: /srv/data/objects
sudo install -m 640 -g objstore s3.json /etc/objstore/s3.json
sudo cp object-store.service /etc/systemd/system/ && sudo systemctl daemon-reload && sudo systemctl enable --now object-store
# 3. the AWS CLI (sudo apt install awscli, or the official installer) and the two profiles
mkdir -p ~/.aws && cp aws-config ~/.aws/config && cp aws-credentials ~/.aws/credentials && chmod 600 ~/.aws/credentials
aws --profile lab-admin s3 mb s3://uploads
```

Any S3-compatible server works; adjust the service file if you use another one.
These files are examples for your practice lab. Read them before you run them, and adapt them to your setup.

## Safety

Run this lab only in your own practice lab. The names, addresses, and data are fictional. Some lessons break things on purpose: never do that on systems you don't own. The scripts are examples, not finished tools: read each one before you run it.
