# The shop's backup job: pg_dump from the same Postgres image the shop runs, plus restic.
FROM localhost:5000/postgres@sha256:6d2a552d849980c6c5618f88297b8754e888ced57a8e44a4973c7da8985a280b
COPY restic /usr/local/bin/restic
COPY backup.sh /usr/local/bin/backup.sh
USER postgres
ENTRYPOINT ["/usr/local/bin/backup.sh"]
