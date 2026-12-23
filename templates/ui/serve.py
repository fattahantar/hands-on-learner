#!/usr/bin/env python3
"""Local-only static server for the learning dashboard.

- Binds to 127.0.0.1 only.
- Serves a fixed allowlist of files from this directory (no directory listing, no traversal).
- Picks the first free port starting at 8080.
"""
import http.server
import socket
import socketserver
import sys
from pathlib import Path

HOST = "127.0.0.1"
START_PORT = 8080
UI_DIR = Path(__file__).resolve().parent

ALLOWED = {
    "/": ("index.html", "text/html; charset=utf-8"),
    "/index.html": ("index.html", "text/html; charset=utf-8"),
    "/app.js": ("app.js", "text/javascript; charset=utf-8"),
    "/style.css": ("style.css", "text/css; charset=utf-8"),
    "/content.json": ("content.json", "application/json; charset=utf-8"),
    "/vendor/mermaid.min.js": ("vendor/mermaid.min.js", "text/javascript; charset=utf-8"),
    "/vendor/marked.umd.js": ("vendor/marked.umd.js", "text/javascript; charset=utf-8"),
    "/vendor/purify.min.js": ("vendor/purify.min.js", "text/javascript; charset=utf-8"),
}

CSP = (
    "default-src 'none'; script-src 'self'; style-src 'self' 'unsafe-inline'; "
    "img-src 'self' data:; connect-src 'self' http://127.0.0.1:* http://localhost:*; "
    "base-uri 'none'; form-action 'none'; frame-ancestors 'none'"
)


class Handler(http.server.BaseHTTPRequestHandler):
    server_version = "LabUI"

    def do_HEAD(self):  # noqa: N802
        self._serve(send_body=False)

    def do_GET(self):  # noqa: N802
        self._serve(send_body=True)

    def _serve(self, send_body):
        path = self.path.split("?", 1)[0]
        if path == "/favicon.ico":
            # Browsers ask for this on their own. Answer "no icon" instead of logging a 404.
            self.send_response(204)
            self.send_header("Content-Length", "0")
            self.end_headers()
            return
        entry = ALLOWED.get(path)
        if entry is None:
            self.send_error(404)
            return
        name, ctype = entry
        file_path = UI_DIR / name
        if not file_path.is_file():
            hint = "Run ui/fetch-vendor.sh" if name.startswith("vendor/") else "Run python3 ui/build.py"
            self.send_error(404, f"Missing {name}. {hint}")
            return
        body = file_path.read_bytes()
        self.send_response(200)
        self.send_header("Content-Type", ctype)
        self.send_header("Content-Length", str(len(body)))
        self.send_header("Cache-Control", "no-store")
        self.send_header("Content-Security-Policy", CSP)
        self.send_header("X-Content-Type-Options", "nosniff")
        self.send_header("Referrer-Policy", "no-referrer")
        self.end_headers()
        if send_body:
            self.wfile.write(body)

    def log_message(self, fmt, *args):
        sys.stderr.write("%s - %s\n" % (self.address_string(), fmt % args))


def free_port(start: int) -> int:
    for port in range(start, start + 50):
        with socket.socket(socket.AF_INET, socket.SOCK_STREAM) as sock:
            if sock.connect_ex((HOST, port)) != 0:
                return port
    raise SystemExit("No free port found in range.")


def main() -> None:
    port = free_port(START_PORT)
    socketserver.TCPServer.allow_reuse_address = True
    with socketserver.TCPServer((HOST, port), Handler) as httpd:
        print(f"Learning dashboard: http://{HOST}:{port}  (Ctrl+C to stop)", flush=True)
        try:
            httpd.serve_forever()
        except KeyboardInterrupt:
            print("\nStopped.")


if __name__ == "__main__":
    main()
