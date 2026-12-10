# P4-V2 · Registries and Image Versioning

Stage 4 · Containers and Kubernetes · Lesson 41 of 99

*A tag is a label someone can move. A digest is the image itself. Run your own registry, push versions, overwrite a tag on purpose, and deploy by digest so you always know what's running.*

**Video:** this lesson's video is linked from chapter P4-V2 of the [*Platform Engineering* companion book](https://payhip.com/b/azNZE).

## Goal

Run a local registry, push two versions, and deploy by digest.

## Before you start

Docker on your lab VM, and your images from P4-V1. Time: about 45 minutes, including the video.

## Files

This folder holds:

- [`WORKSHEET.md`](WORKSHEET.md)

## Steps

1. Start the registry, and check its empty catalog:
```
docker run -d --name registry -p 5000:5000 --restart unless-stopped registry:2
curl -s http://localhost:5000/v2/_catalog
```
2. Tag and push two versions, and tag 1.1 as `latest` too:
```
docker tag hello:1.0 localhost:5000/hello:1.0 && docker push localhost:5000/hello:1.0
docker tag hello:1.1 localhost:5000/hello:1.1 && docker push localhost:5000/hello:1.1
docker tag hello:1.1 localhost:5000/hello:latest && docker push localhost:5000/hello:latest
curl -s http://localhost:5000/v2/hello/tags/list
```
3. Record each digest: `docker inspect --format '{{index .RepoDigests 0}}' localhost:5000/hello:1.0`
4. Build a patched image, push it as `1.0` again, and show that a fresh pull of `:1.0` now gets a different digest and answer.
5. Remove your local copies, then pull and run the original by its digest: `docker run --rm localhost:5000/hello@sha256:<digest>`
6. Delete the patched image by digest, as the README shows, then run the registry's garbage collection, and check its storage.

## You're done when

- [ ] You've recorded the digests of 1.0, 1.1, and the patched image.
- [ ] You've run the original 1.0 by digest after the tag was overwritten.
- [ ] The patched image is deleted, and garbage collection has run.

## If it doesn't work

- **Docker says the registry gives an HTTP response to an HTTPS client.** Use `localhost:5000`, which Docker allows over plain HTTP. Any other name needs TLS, or an `insecure-registries` entry for the lab.
- **Deleting returns 405.** Deletes are off by default. Start the registry with `REGISTRY_STORAGE_DELETE_ENABLED=true`, as the README shows.

## About this kit

Needs Docker and the `hello` image from the previous lab (`docker build --build-arg VERSION=1.0 -t hello:1.0 .` in its `after/` folder).

```bash
docker run -d --name registry --restart always -p 5000:5000 -v registry-data:/var/lib/registry registry:2
curl -s localhost:5000/v2/_catalog
```

The registry runs over plain HTTP on localhost, which Docker allows for `localhost` only. For anything else, use HTTPS and authentication.
See `WORKSHEET.md` for the steps. These are examples for your practice lab: read them before you run them.

## Safety

Run this lab only in your own practice lab. The names, addresses, and data are fictional. Some lessons break things on purpose: never do that on systems you don't own. The scripts are examples, not finished tools: read each one before you run it.
