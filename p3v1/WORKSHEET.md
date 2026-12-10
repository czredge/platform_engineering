# Worksheet: make a service survive failure

Paste the command output that proves each step.

1. **Unit file.** Install `hello.service` (or write your own for another small app). Paste `systemctl cat hello`.
2. **Own user, enabled, starts at boot.** Paste `systemctl status hello` (show `enabled` and `active`), and `ps -o user= -p <MainPID>`. Reboot, then paste `systemctl is-active hello`.
3. **Restart policy.**
   - `sudo kill -9 <MainPID>`, wait three seconds, paste the new `MainPID`.
   - `sudo kill <MainPID>`. Does it come back? Paste `systemctl is-active hello` and explain why in one sentence.
   - Add a drop-in with `Restart=always` (`sudo systemctl edit hello`). Repeat the plain kill. What changed?
4. **Start limit and a crash loop.**
   - Add `StartLimitIntervalSec=60` and `StartLimitBurst=3` under `[Unit]` in a drop-in.
   - Break the app on purpose, for example `Environment=HELLO_PORT=eighty`.
   - Paste the journal lines that show the cause and `Start request repeated too quickly`, and `systemctl --failed`.
   - Fix it, run `sudo systemctl reset-failed hello`, start it, and paste `systemctl is-active hello`.
5. **Bonus: timer.** Install `hello-check.service` and `hello-check.timer`. Paste `systemctl list-timers hello-check` and one `hello OK` and one `hello DOWN` line from the journal.

**Reflect:** which of your own services at work would fail silently today? What would you add to its unit file?
