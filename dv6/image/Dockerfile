# Builds on the shop's Python base (Python 3.14 in /venv, with psycopg); adds DuckDB, PyArrow, PyYAML.
FROM localhost:5000/shop@sha256:870537bdbe2ec06529b520b9886747ac78163cfb04364dc622951683463502f9
COPY pkgs/ /venv/lib/python3.14/site-packages/
COPY app/ /pipeline/
WORKDIR /pipeline
ENTRYPOINT ["/venv/bin/python"]
CMD ["run.py"]
