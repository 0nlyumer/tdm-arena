#!/usr/bin/env python3
"""Local drip server for the updater QA harnesses (child BC).

AX ka drip server saved nahi tha (AZ gap) -- ye wohi kaam karta hai aur
repo mein rehta hai taake dev_update / dev_v64ax_update dobara chal saken.

Usage:
  update_drip_server.py --dir /tmp/bc-upd --port 8943 \
      [--rate 700000] [--drop-first-at 1638400]

Serves files from --dir (version.json, version_bad.json, *.pck) with
HTTP Range support (206), dripping at --rate bytes/s. With
--drop-first-at N the first pack GET is cut after N bytes (connection
closed mid-body) so auto-retry + Range resume is exercised; later
requests are served normally. Every request is logged to stdout.
"""
import argparse
import os
import re
import socket
import sys
import time
from http.server import BaseHTTPRequestHandler, ThreadingHTTPServer


def make_handler(root, rate, drop_first_at):
    state = {"dropped": False}

    class Handler(BaseHTTPRequestHandler):
        protocol_version = "HTTP/1.1"

        def log_message(self, fmt, *args):
            sys.stdout.write("[DRIP] %s\n" % (fmt % args))
            sys.stdout.flush()

        def do_GET(self):
            name = os.path.basename(self.path.split("?")[0])
            path = os.path.join(root, name)
            if not name or not os.path.isfile(path):
                self.send_response(404)
                self.send_header("Content-Length", "0")
                self.end_headers()
                return
            size = os.path.getsize(path)
            start, end = 0, size - 1
            rng = self.headers.get("Range", "")
            m = re.match(r"bytes=(\d+)-(\d*)$", rng or "")
            if m:
                start = int(m.group(1))
                if m.group(2):
                    end = min(int(m.group(2)), size - 1)
                if start >= size:
                    self.send_response(416)
                    self.send_header("Content-Range", "bytes */%d" % size)
                    self.send_header("Content-Length", "0")
                    self.end_headers()
                    self.log_message("%s Range=%s -> 416", name, rng)
                    return
            length = end - start + 1
            drop = (drop_first_at > 0 and not state["dropped"]
                    and name.endswith(".pck") and start == 0
                    and length > drop_first_at)
            if drop:
                state["dropped"] = True
            self.send_response(206 if m else 200)
            self.send_header("Content-Type", "application/octet-stream")
            self.send_header("Accept-Ranges", "bytes")
            if m:
                self.send_header("Content-Range",
                                 "bytes %d-%d/%d" % (start, end, size))
            self.send_header("Content-Length", str(length))
            self.end_headers()
            self.log_message("%s Range=%s -> %d bytes %d-%d%s",
                             name, rng or "-", 206 if m else 200,
                             start, end, " DROP" if drop else "")
            sent = 0
            limit = drop_first_at if drop else length
            chunk = 16384
            t0 = time.time()
            try:
                with open(path, "rb") as f:
                    f.seek(start)
                    while sent < limit:
                        data = f.read(min(chunk, limit - sent))
                        if not data:
                            break
                        self.wfile.write(data)
                        self.wfile.flush()
                        sent += len(data)
                        if rate > 0:
                            want = sent / rate
                            lag = want - (time.time() - t0)
                            if lag > 0:
                                time.sleep(lag)
            except (BrokenPipeError, ConnectionResetError):
                self.log_message("%s client went away at %d", name, sent)
                return
            if drop:
                self.log_message("%s dropped after %d bytes", name, sent)
                try:
                    self.connection.shutdown(socket.SHUT_RDWR)
                except OSError:
                    pass
                self.close_connection = True

    return Handler


def main():
    ap = argparse.ArgumentParser()
    ap.add_argument("--dir", required=True)
    ap.add_argument("--port", type=int, default=8943)
    ap.add_argument("--rate", type=int, default=700000,
                    help="bytes/s drip (0 = full speed)")
    ap.add_argument("--drop-first-at", type=int, default=0,
                    help="cut first pack GET after this many bytes")
    args = ap.parse_args()
    srv = ThreadingHTTPServer(
        ("127.0.0.1", args.port),
        make_handler(args.dir, args.rate, args.drop_first_at))
    print("[DRIP] serving %s on 127.0.0.1:%d rate=%d drop_first=%d"
          % (args.dir, args.port, args.rate, args.drop_first_at),
          flush=True)
    srv.serve_forever()


if __name__ == "__main__":
    main()
