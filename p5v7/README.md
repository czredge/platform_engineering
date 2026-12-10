# P5-V7 · Securing the Software Supply Chain

Stage 5 · Delivery: CI/CD and GitOps · Lesson 57 of 99

*Can you prove the image in production is the one your pipeline built? Generate SBOMs, sign images by digest, attach a signed SBOM, and add a gate that blocks anything your pipeline didn't sign, including an image signed with someone else's key.*

**Video:** this lesson's video is linked from chapter P5-V7 of the [*Platform Engineering* companion book](https://payhip.com/b/azNZE).

## Goal

Generate an SBOM with Syft, sign the image with cosign, and only allow signed images.

## Before you start

Syft, cosign, and the Kyverno CLI installed; your registry from P4-V2. Time: about 75 minutes, including the video.

## Files

This folder holds:

- [`WORKSHEET.md`](WORKSHEET.md)
- [`build/sign-and-attest.sh`](build/sign-and-attest.sh)
- [`hello-deploy/.github/workflows/gate.yml`](hello-deploy/.github/workflows/gate.yml)
- [`hello-deploy/policies/only-signed-images.yaml`](hello-deploy/policies/only-signed-images.yaml)

## Steps

1. Generate SBOMs for your images, and find one package across them:
```
syft localhost:5000/hello@sha256:<digest> -o table
syft localhost:5000/postgres:18 -o table | grep -i openssl
```
2. Make a key pair, sign your image by digest, and verify it:
```
cosign generate-key-pair
cosign sign --key cosign.key localhost:5000/hello@sha256:<digest>
cosign verify --key cosign.pub localhost:5000/hello@sha256:<digest>
```
3. Attach the SBOM as a signed attestation, and read it back:
```
syft localhost:5000/hello@sha256:<digest> -o spdx-json > sbom.json
cosign attest --key cosign.key --type spdxjson --predicate sbom.json localhost:5000/hello@sha256:<digest>
cosign verify-attestation --key cosign.pub --type spdxjson localhost:5000/hello@sha256:<digest>
```
4. In a pipeline, the folder's `build/sign-and-attest.sh` does steps 2 and 3 in one go. Add the folder's gate (`hello-deploy/policies/only-signed-images.yaml`) to your deployment repository, and run it on a change that points at an unsigned image:
```
kyverno apply policies/only-signed-images.yaml --resource apps/hello/deployment.yaml
echo "exit=$?"
```
5. Make a second key pair, sign another image with it, and show that verifying with the pipeline's key fails.

## You're done when

- [ ] You've found one package across your images' SBOMs.
- [ ] Your image is signed by digest, with a signed SBOM attached.
- [ ] The gate blocks an unsigned image and an image signed with another key.

## If it doesn't work

- **`cosign sign` fails looking up Sigstore's signing config.** Your lab can't reach the public Sigstore services. Use the offline flags in the README; with internet access, keep the transparency log on.
- **The gate prints a failure but your CI step passes.** Check the exit code of `kyverno` itself, not of a pipe after it.

## About this kit

Builds on the GitOps lab (the `hello-deploy` repository and the local registry).

| File | What it is |
|---|---|
| `build/sign-and-attest.sh` | what the build pipeline runs after pushing an image: SBOM with Syft, signature and signed SBOM with cosign, then a check |
| `hello-deploy/policies/only-signed-images.yaml` | a Kyverno ImageValidatingPolicy: images from your registry must be signed by the pipeline's key |
| `hello-deploy/.github/workflows/gate.yml` | runs that policy on every pull request to the deployment repo |
| `WORKSHEET.md` | the task, step by step |

```bash
export SYFT_CHECK_FOR_APP_UPDATE=false
syft -q localhost:5000/hello@sha256:<digest> -o table          # the SBOM
cosign generate-key-pair                                       # keep cosign.key in your secret store
build/sign-and-attest.sh localhost:5000/hello@sha256:<digest>
kyverno apply policies/only-signed-images.yaml --resource apps/hello/deployment.yaml   # the gate; exit 1 = blocked
```

The same policy can run in the cluster, enforced by Kyverno's admission controller, so nothing unsigned starts even if it skips the pull request.
Hosted CI can sign "keyless" with its own identity instead of a key file. That needs the public Sigstore services, which this lab can't reach.
These are examples for your practice lab: read them before you run them.

## Safety

Run this lab only in your own practice lab. The names, addresses, and data are fictional. Some lessons break things on purpose: never do that on systems you don't own. The scripts are examples, not finished tools: read each one before you run it.
