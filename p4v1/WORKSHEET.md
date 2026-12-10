# Worksheet: shrink, de-root and scan an image

1. **First try.** `time docker build -t hello-py:before before/`. Paste the time, `docker images hello-py:before` and `docker run --rm hello-py:before id`.
2. **Layers.** Paste `docker history hello-py:before`. Which layer is biggest, and why?
3. **Cache order.** Change one line of `app.py` and rebuild with `--progress=plain`. Which steps ran again? Now build `Dockerfile.better`, change `app.py` again, rebuild, and paste the lines that show pip was `CACHED`.
4. **Multi-stage.** Build `after/` and paste the sizes of all three images. By what factor did it shrink?
5. **Not root.** Paste `docker inspect -f "{{.Config.User}}"` for each image. What happens with `docker run --rm hello:1.0 id`, and why?
6. **Scan.** `pip-audit -r before/requirements.txt`. Upgrade Flask until it reports no known vulnerabilities, and paste the final result.

**Reflect:** pick one image your team ships. What would you remove from it first?
