# P3-V7 · Handling Secrets

Stage 3 · Linux and Networking for Production · Lesson 38 of 99

*A password committed to Git stays in its history forever. Find secrets with a scanner, learn why rotation beats deletion, and give services credentials that other users can't read.*

**Video:** this lesson's video is linked from chapter P3-V7 of the [*Platform Engineering* companion book](https://payhip.com/b/azNZE).

## Goal

Move a hard-coded password into a protected file, rotate it, and confirm what Git history still holds.

## Before you start

Your lab VM. Install gitleaks, as the README shows. Time: about 60 minutes, including the video.

## Files

This folder holds:

- [`.gitleaks.toml`](.gitleaks.toml)
- [`WORKSHEET.md`](WORKSHEET.md)
- [`hello-report-env.service`](hello-report-env.service)
- [`hello-report.service`](hello-report.service)
- [`make-sample-repo.sh`](make-sample-repo.sh)
- [`report.py`](report.py)

## Steps

1. Scan the sample repository with the default rules, then with the folder's `.gitleaks.toml`, and record what each finds:
```
gitleaks git -v sample-repo
gitleaks git -v --config .gitleaks.toml sample-repo
```
2. Change `report.py` to read the password from the credentials folder, as the README shows, and commit. Scan the files on disk, then the history, and find the commits with `git log -S DB_PASSWORD`.
3. Rotate: make a new password, and store it so only root can read it:
```
sudo install -d -m 700 /etc/hello
openssl rand -base64 24 | sudo tee /etc/hello/db-password >/dev/null
sudo chmod 600 /etc/hello/db-password
```
4. Install the folder's `hello-report.service` with `LoadCredential`, and run it. Prove that your user and the `hello` user can't read the stored file, and that `systemctl show hello-report` reveals nothing.
5. In your notes, explain why the old password is still in Git history, and why that no longer matters.

## You're done when

- [ ] Your tuned scanner finds the committed password, with its commit.
- [ ] The report runs with the rotated password through `LoadCredential`.
- [ ] Neither your user nor the service user can read the stored file, and `systemctl show` reveals nothing.

## If it doesn't work

- **The scanner finds nothing.** Default rules look for known key formats. Use the custom rule, which extends the defaults.
- **The service can't find its credential.** Read it from `$CREDENTIALS_DIRECTORY/db-password`, not from `/etc/hello`. Check the unit with `systemctl cat hello-report`.

## About this kit

Run everything inside your practice lab VM. Every password here is fake and lab-only.
Needs `git`, `openssl` and [gitleaks](https://github.com/gitleaks/gitleaks) (download the release for your platform).

| File | What it is |
|---|---|
| `make-sample-repo.sh` | creates `hello-report/`, a repository with a password committed in `report.py` |
| `.gitleaks.toml` | extends gitleaks' default rules with a rule for `*_PASSWORD = "..."` |
| `report.py` | the fixed script: reads the password from a credential file |
| `hello-report.service` | runs the report with `LoadCredential=` |
| `hello-report-env.service` | the tempting, wrong way (password in `Environment=`): for the demo only |
| `WORKSHEET.md` | the task, step by step |

```bash
./make-sample-repo.sh && cd hello-report
gitleaks git -v .                        # default rules
cp ../.gitleaks.toml . && gitleaks git -v .   # with the team rule
```

These files are examples for your practice lab. Read them before you run them, and adapt them to your setup.

## Safety

Run this lab only in your own practice lab. The names, addresses, and data are fictional. Some lessons break things on purpose: never do that on systems you don't own. The scripts are examples, not finished tools: read each one before you run it.
