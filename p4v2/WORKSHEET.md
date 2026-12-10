# Worksheet: version and deploy by digest

1. **Registry.** Start the registry and paste `curl -s localhost:5000/v2/_catalog`.
2. **Push.** Tag and push `hello:1.0`; build and push `1.1` (`--build-arg VERSION=1.1`); also tag 1.1 as `latest`. Paste the tags list.
3. **Digests.** Paste the digest of each tag (`docker inspect -f "{{index .RepoDigests 0}}" ...`). Which tags share a digest?
4. **Move a tag.** Rebuild with `VERSION=1.0-patched`, push it as `:1.0`, run it and paste its answer. What would happen to a server that pulls `hello:1.0` tomorrow?
5. **By digest.** Remove your local copies (`docker rmi`), pull the *original* 1.0 by digest, run it, and paste its answer.

**Reflect:** how does your team know which exact image is running in production right now?
6. **Clean up.** Delete the patched image by digest (`curl -X DELETE localhost:5000/v2/hello/manifests/<digest>`), then run `docker exec registry docker-registry garbage-collect /etc/docker/registry/config.yml` (with the official image: `registry garbage-collect /etc/distribution/config.yml`). What happened to the tag, and to the storage?
