# The model server image. A real one (llama.cpp server, Ollama, vLLM) is the same idea: the server in the image,
# the model's weights (gigabytes) on a volume, so a new model doesn't mean a new image.
FROM localhost:5000/shop@sha256:870537bdbe2ec06529b520b9886747ac78163cfb04364dc622951683463502f9
USER root
COPY wheels /tmp/wheels
RUN /venv/bin/pip install --no-cache-dir --no-index --find-links /tmp/wheels fastapi uvicorn prometheus_client && rm -rf /tmp/wheels
COPY mimic.py serve.py /model/
WORKDIR /model
USER 65532:65532
EXPOSE 8000
CMD ["/venv/bin/uvicorn", "serve:app", "--host", "0.0.0.0", "--port", "8000", "--log-level", "warning"]
