# Worksheet: prove where an image came from

1. **SBOM.** Generate SBOMs for your app image and your database image. How many packages in each? Find the OpenSSL version in the database image.
2. **Keys.** Generate a cosign key pair with a password. Where would the private key live in your real CI?
3. **Sign.** Sign your app image by digest. Verify it. Then verify an image you didn't sign. Paste both results.
4. **Signed SBOM.** Attach the SBOM as an attestation. Read it back with `cosign verify-attestation` and list its packages.
5. **The gate.** Add `only-signed-images.yaml` to your deployment repo. Open a change to an unsigned image and run the gate. What's the exit code?
6. **Fix it properly.** Get the image signed by the pipeline, then run the gate again.
7. **Wrong key.** Sign an image with a different key pair. Does your gate accept it?

**Reflect:** if someone pushed an image to your registry tonight, what would stop it reaching production?
