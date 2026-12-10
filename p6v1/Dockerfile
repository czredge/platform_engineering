FROM ubuntu:26.04
RUN apt-get update && apt-get install -y --no-install-recommends python3 python3-venv && rm -rf /var/lib/apt/lists/* \
 && python3 -m venv /venv
COPY requirements.txt /app/
RUN /venv/bin/pip install --no-cache-dir -r /app/requirements.txt
COPY telemetry.py shop.py payments.py /app/
WORKDIR /app
USER 65532:65532
ENV PYTHONUNBUFFERED=1
CMD ["/venv/bin/python", "shop.py"]
