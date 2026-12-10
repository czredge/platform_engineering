#!/usr/bin/env bash
# Run by the pipeline after it pushes an image. Usage: sign-and-attest.sh registry/name@sha256:...
# Needs: syft, cosign, COSIGN_PASSWORD and cosign.key (from your CI secret store).
set -euo pipefail
image="$1"
case "$image" in *@sha256:*) ;; *) echo "sign by digest, not by tag: $image" >&2; exit 1 ;; esac

export SYFT_CHECK_FOR_APP_UPDATE=false
syft -q "$image" -o spdx-json=sbom.spdx.json                 # what's inside
cosign sign   --yes --key cosign.key "$image"                # who built it
cosign attest --yes --key cosign.key --type spdxjson --predicate sbom.spdx.json "$image"   # SBOM, signed
# Lab without internet access to the public transparency log: add
#   --tlog-upload=false --use-signing-config=false   (to sign/attest)
#   --insecure-ignore-tlog=true                       (to verify)
cosign verify --key cosign.pub "$image" > /dev/null && echo "signed and verified: $image"
