"""Minimal teaching app: HTTP + SQLite, no third-party dependencies."""
import os
import sqlite3
from http.server import BaseHTTPRequestHandler, ThreadingHTTPServer

DB = os.environ.get("DB_PATH", "/data/counter.db")
VERSION = os.environ.get("APP_VERSION", "v1")


def initialize():
    with sqlite3.connect(DB, timeout=10) as db:
        db.execute("CREATE TABLE IF NOT EXISTS counter (id INTEGER PRIMARY KEY, hits INTEGER NOT NULL)")
        db.execute("INSERT OR IGNORE INTO counter VALUES (1, 0)")


def next_count():
    with sqlite3.connect(DB, timeout=10) as db:
        db.execute("UPDATE counter SET hits = hits + 1 WHERE id = 1")
        return db.execute("SELECT hits FROM counter WHERE id = 1").fetchone()[0]


class Handler(BaseHTTPRequestHandler):
    def do_GET(self):
        if self.path == "/health":
            status, body = 200, "ok\n"
        elif self.path == "/":
            status, body = 200, f"version={VERSION}\ncount={next_count()}\n"
        else:
            status, body = 404, "not found\n"
        payload = body.encode("utf-8")
        self.send_response(status)
        self.send_header("Content-Type", "text/plain; charset=utf-8")
        self.send_header("Content-Length", str(len(payload)))
        self.end_headers()
        self.wfile.write(payload)


if __name__ == "__main__":
    initialize()
    ThreadingHTTPServer(("0.0.0.0", 8000), Handler).serve_forever()
