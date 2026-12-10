# The "first try" image: it works, but it's big, slow to rebuild, and runs as root.
FROM ubuntu:26.04
RUN apt-get update && apt-get install -y python3 python3-pip curl vim
COPY . /app
RUN pip install --break-system-packages -r /app/requirements.txt
CMD ["python3", "/app/app.py"]
