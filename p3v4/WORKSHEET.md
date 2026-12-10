# Worksheet: issue, serve and watch a certificate

1. **Lab CA.** Run `./make-lab-ca.sh`. Paste the subject, issuer, dates and subjectAltName of `hello.crt`. Why is `ca.key` the most sensitive file here?
2. **Serve HTTPS.** Install `hello-tls.conf`, test and reload. Paste:
   - `curl -sS https://hello.lab.example` (before trusting the CA): what error, and why?
   - the same with `--cacert ~/pki/ca.crt`, and after `update-ca-certificates`.
   - `curl -sI http://hello.lab.example | head -1`
3. **The chain.** Paste the `s:`, `i:`, `Protocol` and `Verify return code` lines from `openssl s_client`. Explain each in one line.
4. **Expiry.** Run `./cert-expiry-check.sh hello.lab.example`. Then sign a 20-day certificate, install it, reload, and run the check again. Paste both results and the exit codes.
   - Bonus: run the check every day with a systemd timer.
5. **Break it on purpose.** Build a CA *without* the `-addext` options and test with `python3 check.py`. Paste the error.

**Reflect:** list every certificate your team owns at work. Which one would expire without anyone noticing?
