# Worksheet: move a service with one record

1. **Run the zone.** Paste `named-checkzone` output and `dig @127.0.0.1 api.lab.example +noall +answer`. What does the number after the name mean?
2. **Find the mistake.** Query `www.lab.example`. What's wrong with the answer, and why didn't `named-checkzone` catch it? Fix it, bump the serial, `sudo rndc reload lab.example`, and paste the new answer.
3. **Clients.** Point the VM's resolver at 127.0.0.1. Paste `getent hosts api.lab.example` and `curl -s http://api.lab.example:8000`.
4. **Move it.**
   - Lower the `api` TTL to 60 (serial +1). Paste the dig answer showing 60.
   - Change `api` to 192.0.2.20 (serial +1). Paste dig and curl. Which client config did you change? (Should be none.)
   - Why do you wait at least the *old* TTL before turning off server-a?
5. **Diagnose.** Add `192.0.2.10 api.lab.example` to `/etc/hosts`. Paste `dig +short`, `getent hosts` and curl. Explain the difference, then remove the line.
6. **Bonus.** Query the SRV record. Which part tells a client the port?

**Reflect:** find three hard-coded IP addresses in configs at work. What name would you give each one?
