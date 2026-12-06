#!/usr/bin/env python3
"""Local JSON-RPC relay for gnokey on this VM.

gnokey's Go HTTP client cannot traverse the VM egress proxy (TLS fails),
while Python urllib honours the proxy env vars. This relay listens on
127.0.0.1:26658 and forwards Tendermint JSON-RPC requests to the Onyx
testnet RPC endpoint, returning responses verbatim.

Usage: python3 rpc_proxy.py [port] [upstream]
"""
import os
import sys
import urllib.request
import urllib.error
from http.server import BaseHTTPRequestHandler, HTTPServer

UPSTREAM = sys.argv[2] if len(sys.argv) > 2 else "https://rpc.onyx.testnets.gno.land"
PORT = int(sys.argv[1]) if len(sys.argv) > 1 else 26658

opener = urllib.request.build_opener(urllib.request.ProxyHandler(urllib.request.getproxies()))


class Relay(BaseHTTPRequestHandler):
    def _forward(self, method):
        length = int(self.headers.get("Content-Length") or 0)
        body = self.rfile.read(length) if length else None
        url = UPSTREAM + self.path
        req = urllib.request.Request(url, data=body, method=method)
        req.add_header("Content-Type", "application/json")
        try:
            with opener.open(req, timeout=60) as resp:
                data = resp.read()
                self.send_response(resp.status)
                self.send_header("Content-Type", "application/json")
                self.send_header("Content-Length", str(len(data)))
                self.end_headers()
                self.wfile.write(data)
        except urllib.error.HTTPError as e:
            data = e.read()
            self.send_response(e.code)
            self.send_header("Content-Type", "application/json")
            self.send_header("Content-Length", str(len(data)))
            self.end_headers()
            self.wfile.write(data)
        except Exception as e:  # noqa: BLE001
            data = ('{"jsonrpc":"2.0","id":"","error":{"code":-32000,"message":"relay: %s"}}' % e).encode()
            self.send_response(502)
            self.send_header("Content-Type", "application/json")
            self.send_header("Content-Length", str(len(data)))
            self.end_headers()
            self.wfile.write(data)

    def do_POST(self):
        self._forward("POST")

    def do_GET(self):
        self._forward("GET")

    def log_message(self, *args):
        pass


if __name__ == "__main__":
    HTTPServer(("127.0.0.1", PORT), Relay).serve_forever()
