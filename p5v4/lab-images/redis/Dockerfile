FROM ubuntu:26.04
RUN apt-get update && apt-get install -y --no-install-recommends redis-server && rm -rf /var/lib/apt/lists/*
USER 999
ENTRYPOINT ["redis-server"]
