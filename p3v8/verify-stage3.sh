#!/bin/bash
# verify-stage3.sh: acceptance checks for the Stage 3 project. Run it as your normal user (it uses sudo where needed).
# Every check prints PASS or FAIL with evidence. Edit the settings to match your build.
NAME=${NAME:-hello.lab.example}
INSTANCES=${INSTANCES:-"hello@8001 hello@8002"}
DATA=${DATA:-/srv/data}
SECRET=${SECRET:-/etc/hello-report/db-password}
REPO=${REPO:-$HOME/hello-report}
pass=0; fail=0
check() {  # check "description" command...
    local desc=$1; shift
    if out=$("$@" 2>&1); then echo "PASS  $desc"; pass=$((pass+1)); else echo "FAIL  $desc"; echo "      ${out:0:160}"; fail=$((fail+1)); fi
}
for u in $INSTANCES; do check "$u active and enabled" sh -c "systemctl is-active -q $u && systemctl is-enabled -q $u"; done
check "nginx config valid" sudo nginx -t -q
check "DNS: $NAME resolves on the lab DNS server" sh -c "dig +short @127.0.0.1 $NAME | grep -q ."
check "HTTPS answers with a trusted certificate" curl -fsS --max-time 3 https://$NAME
check "HTTP redirects to HTTPS" sh -c "curl -sI http://$NAME | head -1 | grep -q 301"
check "certificate valid for 30+ days" sh -c "echo | openssl s_client -connect $NAME:443 -servername $NAME 2>/dev/null | openssl x509 -noout -checkend 2592000"
first=${INSTANCES%% *}
check "failover: 10 requests OK with $first stopped" sh -c "sudo systemctl stop $first; ok=0; for i in \$(seq 10); do curl -fsS -o /dev/null --max-time 3 https://$NAME && ok=\$((ok+1)); done; sudo systemctl start $first; [ \$ok -eq 10 ] || { echo \"\$ok/10 OK\"; exit 1; }"
check "data volume mounted at $DATA" mountpoint -q $DATA
check "object storage active" systemctl is-active -q object-store
check "headroom: space and inodes under 80%" sh -c "df --output=pcent,ipcent $DATA | tail -1 | tr -d '%' | awk '{exit (\$1>=80 || \$2>=80)}'"
check "secret file is root-only (600)" sh -c "[ \"\$(sudo stat -c '%a %U' $SECRET)\" = '600 root' ]"
check "no secrets in the current files of $REPO" gitleaks dir --no-banner --log-level error $REPO
echo "----"; echo "$pass passed, $fail failed"; [ $fail -eq 0 ]
