#!/bin/sh
# hello-check: one health check of the hello app; the result goes to the journal.
if curl -fsS --max-time 3 http://127.0.0.1:8000/ >/dev/null; then
    echo "hello OK"
else
    echo "hello DOWN" >&2
    exit 1
fi
