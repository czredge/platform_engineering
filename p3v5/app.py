#!/usr/bin/env python3
"""hello: a tiny web app for the practice lab. It answers with its name and process ID.
Settings (environment): HELLO_PORT (default 8000), HELLO_ADDR (default 0.0.0.0), HELLO_NAME (default: the host name)."""
import os, http.server, socketserver

PORT = int(os.environ.get("HELLO_PORT", "8000"))
ADDR = os.environ.get("HELLO_ADDR", "0.0.0.0")
NAME = os.environ.get("HELLO_NAME", os.uname().nodename)

class Handler(http.server.BaseHTTPRequestHandler):
    def do_GET(self):
        body = f"hello from {NAME}, pid {os.getpid()}\n".encode()
        self.send_response(200)
        self.send_header("Content-Type", "text/plain")
        self.send_header("Content-Length", str(len(body)))
        self.end_headers()
        self.wfile.write(body)

    def log_message(self, fmt, *args):
        print(f"{self.address_string()} {fmt % args}", flush=True)   # goes to the journal

socketserver.TCPServer.allow_reuse_address = True
with socketserver.TCPServer((ADDR, PORT), Handler) as srv:
    print(f"hello listening on {ADDR}:{PORT}", flush=True)
    srv.serve_forever()
