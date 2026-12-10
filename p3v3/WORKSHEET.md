# Worksheet: survive one instance failing

1. **Two instances.** Paste `systemctl status hello@8001 hello@8002 --no-pager | grep -E "●|Active|Main PID"`.
2. **The proxy.** Paste the output of `sudo nginx -t`. Then send 10 requests and paste which PIDs answered. Are they in strict turns? Why or why not? (Hint: `ps -C nginx -o pid,args`.)
3. **Failover.** In one terminal run `while true; do curl -s -o /dev/null -w "%{http_code}\n" $URL; sleep 0.5; done`. In another, `sudo systemctl stop hello@8002`.
   - Did any request fail? Paste the matching line from `/var/log/nginx/error.log`.
   - Start it again. How long until it answers requests again, and which setting decides that?
4. **Sticky sessions.** Add `ip_hash;` to the upstream, test and reload. Send 10 requests and paste the PIDs.
   - In one sentence: when would an app need sticky sessions, and what's the better fix?

**Reflect:** the proxy is now the single point of failure. Name two ways real teams remove it.
