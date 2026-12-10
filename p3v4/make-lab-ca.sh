#!/bin/sh
# make-lab-ca.sh: a lab-only certificate authority and one server certificate for hello.lab.example.
# Never use this CA outside your practice lab.
set -e
mkdir -p ~/pki && cd ~/pki
openssl req -x509 -newkey ec -pkeyopt ec_paramgen_curve:P-256 -nodes -days 3650 \
  -keyout ca.key -out ca.crt -subj "/CN=Lab Root CA" \
  -addext "basicConstraints=critical,CA:TRUE" -addext "keyUsage=critical,keyCertSign,cRLSign"
openssl req -newkey ec -pkeyopt ec_paramgen_curve:P-256 -nodes \
  -keyout hello.key -out hello.csr -subj "/CN=hello.lab.example"
openssl x509 -req -in hello.csr -CA ca.crt -CAkey ca.key -days 90 -extfile "$(dirname "$0")/hello.ext" -out hello.crt
chmod 600 ca.key hello.key
openssl x509 -in hello.crt -noout -subject -issuer -dates -ext subjectAltName
