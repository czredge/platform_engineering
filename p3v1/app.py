#!/usr/bin/env python3
"""hello: a tiny web app for the practice lab. It answers on port 8000 with its process ID."""
import os, http.server, socketserver

PORT = int(os.environ.get("HELLO_PORT", "8000"))

class Handler(http.server.BaseHTTPRequestHandler):
    def do_GET(self):
        body = f"hello from {os.uname().nodename}, pid {os.getpid()}\n".encode()
        self.send_response(200)
        self.send_header("Content-Type", "text/plain")
        self.send_header("Content-Length", str(len(body)))
        self.end_headers()
        self.wfile.write(body)

    def log_message(self, fmt, *args):
        print(f"{self.address_string()} {fmt % args}", flush=True)   # goes to the journal

socketserver.TCPServer.allow_reuse_address = True
with socketserver.TCPServer(("0.0.0.0", PORT), Handler) as srv:
    print(f"hello listening on port {PORT}", flush=True)
    srv.serve_forever()
