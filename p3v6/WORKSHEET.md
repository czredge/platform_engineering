# Worksheet: store uploads and watch headroom

1. **Data volume.** Paste `df -h /srv/data` and `df -i /srv/data`. Why keep app data off `/`?
2. **Object store.** Paste `systemctl status object-store --no-pager | head -5`. What does `RequiresMountsFor=/srv/data` prevent?
3. **Least privilege.**
   - As `hello-app`, upload two files to `s3://uploads/invoices/` and list them.
   - As `hello-app`, try to create a bucket and to list another bucket. Paste both errors.
4. **Inside the store.** `sudo ls /srv/data/objects`. Where are your files? Why should you never edit these directly?
5. **Headroom.**
   - Run `./check-headroom.sh /srv/data`.
   - `sudo fallocate -l 760M /srv/data/big.bin`, run the check again, paste the result and exit code, then delete the file.
   - Create thousands of tiny files until it fails. Paste the error, `df -h` and `df -i`, and the check's output.
6. **Bonus.** Run the check every 10 minutes with a systemd timer, and send its output to the journal.

**Reflect:** which servers at work keep app data on the system disk? What would fill up first: space or inodes?
