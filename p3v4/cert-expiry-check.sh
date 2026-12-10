#!/bin/sh
# cert-expiry-check: warn when a site's certificate expires within N days (default 30).
# usage: cert-expiry-check.sh host[:port] [days]
host=${1:?usage: cert-expiry-check.sh host[:port] [days]}; days=${2:-30}
case $host in *:*) ;; *) host=$host:443 ;; esac
cert=$(echo | openssl s_client -connect "$host" -servername "${host%:*}" 2>/dev/null | openssl x509 2>/dev/null) \
  || { echo "CRITICAL $host: no certificate"; exit 2; }
end=$(echo "$cert" | openssl x509 -noout -enddate | cut -d= -f2)
if echo "$cert" | openssl x509 -noout -checkend $((days * 86400)) >/dev/null; then
    echo "OK $host: expires $end"
else
    echo "WARNING $host: expires $end (within $days days)"; exit 1
fi
