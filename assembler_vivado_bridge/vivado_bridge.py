#!/usr/bin/env python3
"""
RV321 local bridge: browser assembler -> program.mem -> Vivado Tcl listener.

Run:
  py vivado_bridge.py --program-mem "C:\\path\\to\\program.mem"

Or set RV321_PROGRAM_MEM before starting the bridge.
The default path matches the recovered full modular CPU project on the original PC.
"""
from http.server import BaseHTTPRequestHandler, ThreadingHTTPServer
from pathlib import Path
import argparse
import json
import os
import socket

HOST = "127.0.0.1"
HTTP_PORT = 8765
TCL_HOST = "127.0.0.1"
TCL_PORT = 8766

DEFAULT_PROGRAM_MEM = Path(
    r"C:\Users\Bhavishya\riscv_single_cycle\riscv_single_cycle.srcs\sources_1\new\program.mem"
)
PROGRAM_MEM = DEFAULT_PROGRAM_MEM


def send_vivado_command(command: str, timeout: float = 180.0) -> str:
    with socket.create_connection((TCL_HOST, TCL_PORT), timeout=5.0) as sock:
        sock.settimeout(timeout)
        sock.sendall((command.strip() + "\n").encode("utf-8"))
        chunks = []
        while True:
            try:
                data = sock.recv(4096)
            except socket.timeout:
                break
            if not data:
                break
            chunks.append(data)
            if b"\n" in data:
                break
        return b"".join(chunks).decode("utf-8", errors="replace").strip()


class Handler(BaseHTTPRequestHandler):
    def send_json(self, status, payload):
        raw = json.dumps(payload).encode("utf-8")
        self.send_response(status)
        self.send_header("Content-Type", "application/json; charset=utf-8")
        self.send_header("Access-Control-Allow-Origin", "*")
        self.send_header("Access-Control-Allow-Methods", "GET, POST, OPTIONS")
        self.send_header("Access-Control-Allow-Headers", "Content-Type")
        self.send_header("Content-Length", str(len(raw)))
        self.end_headers()
        self.wfile.write(raw)

    def do_OPTIONS(self):
        self.send_response(204)
        self.send_header("Access-Control-Allow-Origin", "*")
        self.send_header("Access-Control-Allow-Methods", "GET, POST, OPTIONS")
        self.send_header("Access-Control-Allow-Headers", "Content-Type")
        self.end_headers()

    def do_GET(self):
        if self.path == "/health":
            self.send_json(200, {"ok": True, "message": "Local bridge is running."})
        else:
            self.send_json(404, {"ok": False, "message": "Unknown endpoint."})

    def do_POST(self):
        if self.path != "/program":
            self.send_json(404, {"ok": False, "message": "Unknown endpoint."})
            return
        try:
            length = int(self.headers.get("Content-Length", "0"))
            if length <= 0 or length > 2_000_000:
                raise ValueError("Request body is empty or too large.")
            data = json.loads(self.rfile.read(length).decode("utf-8"))
            mem = data.get("mem", "")
            if not isinstance(mem, str) or not mem.strip():
                raise ValueError("No machine code received. Assemble valid code first.")

            words = [line.strip() for line in mem.splitlines() if line.strip()]
            for word in words:
                if len(word) != 8 or any(c not in "0123456789abcdefABCDEF" for c in word):
                    raise ValueError("Invalid program.mem data: expected one 8-digit hex word per line.")

            target = PROGRAM_MEM
            if not target.parent.is_dir():
                raise FileNotFoundError(f"Project folder not found: {target.parent}")
            if target.exists():
                backup = target.with_suffix(target.suffix + ".backup")
                backup.write_bytes(target.read_bytes())
            target.write_text("\n".join(words) + "\n", encoding="ascii")
            print(f"Updated {target} ({len(words)} instruction word(s)).")

            try:
                response = send_vivado_command("RUN_SIM")
                self.send_json(200, {
                    "ok": True,
                    "message": f"Updated program.mem with {len(words)} word(s). Vivado response: {response or 'simulation command sent.'}"
                })
            except OSError as exc:
                self.send_json(200, {
                    "ok": True,
                    "message": f"program.mem updated, but Vivado Tcl listener is unavailable on port {TCL_PORT}: {exc}"
                })
        except Exception as exc:
            self.send_json(400, {"ok": False, "message": str(exc)})

    def log_message(self, fmt, *args):
        print("[HTTP]", fmt % args)


if __name__ == "__main__":
    parser = argparse.ArgumentParser()
    parser.add_argument("--program-mem", help="Full path to the target Vivado program.mem")
    args = parser.parse_args()
    configured = args.program_mem or os.environ.get("RV321_PROGRAM_MEM")
    if configured:
        PROGRAM_MEM = Path(configured).expanduser().resolve()

    print("RV321 -> Vivado local bridge")
    print(f"HTTP endpoint: http://{HOST}:{HTTP_PORT}")
    print(f"program.mem:   {PROGRAM_MEM}")
    print("Keep this terminal open. Press Ctrl+C to stop.")
    try:
        ThreadingHTTPServer((HOST, HTTP_PORT), Handler).serve_forever()
    except OSError as exc:
        print(f"Could not start HTTP bridge: {exc}")
        raise
