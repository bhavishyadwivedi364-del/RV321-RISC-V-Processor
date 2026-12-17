#!/usr/bin/env python3
"""
Local bridge for RV321 Assembler -> Vivado GUI.
Only listens on 127.0.0.1. Edit PROGRAM_MEM to match your Vivado project.
"""
from http.server import BaseHTTPRequestHandler, ThreadingHTTPServer
from pathlib import Path
import json
import socket
import threading
import time

HOST = "127.0.0.1"
HTTP_PORT = 8765
VIVADO_TCL_HOST = "127.0.0.1"
VIVADO_TCL_PORT = 8766

# IMPORTANT: verify this path in Vivado Sources > Memory File > program.mem.
PROGRAM_MEM = Path(r"C:\Users\Bhavishya\riscv_single_cycle\riscv_single_cycle.srcs\sim_1\new\program.mem")

def send_vivado_command(command: str, timeout: float = 3.0) -> str:
    with socket.create_connection((VIVADO_TCL_HOST, VIVADO_TCL_PORT), timeout=timeout) as sock:
        sock.settimeout(timeout)
        sock.sendall((command.strip() + "\n").encode("utf-8"))
        chunks = []
        try:
            while True:
                data = sock.recv(4096)
                if not data:
                    break
                chunks.append(data)
                if b"\n" in data:
                    break
        except socket.timeout:
            pass
        return b"".join(chunks).decode("utf-8", errors="replace").strip()

class Handler(BaseHTTPRequestHandler):
    def _send(self, status, payload):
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
            self._send(200, {"ok": True, "message": "Local bridge is running."})
        else:
            self._send(404, {"ok": False, "message": "Unknown endpoint."})

    def do_POST(self):
        if self.path != "/program":
            self._send(404, {"ok": False, "message": "Unknown endpoint."})
            return
        try:
            length = int(self.headers.get("Content-Length", "0"))
            if length <= 0 or length > 2_000_000:
                raise ValueError("Request body is empty or too large.")
            data = json.loads(self.rfile.read(length).decode("utf-8"))
            mem = data.get("mem", "")
            if not isinstance(mem, str) or not mem.strip():
                raise ValueError("No machine code received. Assemble valid code first.")
            # Only accept one 32-bit hex word per line to avoid writing arbitrary content.
            words = [line.strip() for line in mem.splitlines() if line.strip()]
            for word in words:
                if len(word) != 8 or any(c not in "0123456789abcdefABCDEF" for c in word):
                    raise ValueError("Invalid program.mem data: expected one 8-digit hex word per line.")
            if not PROGRAM_MEM.parent.exists():
                raise FileNotFoundError(
                    f"Project folder not found: {PROGRAM_MEM.parent}. Edit PROGRAM_MEM in vivado_bridge.py."
                )
            # Backup the previous memory file before replacing it.
            if PROGRAM_MEM.exists():
                backup = PROGRAM_MEM.with_suffix(PROGRAM_MEM.suffix + ".backup")
                backup.write_bytes(PROGRAM_MEM.read_bytes())
            PROGRAM_MEM.write_text("\n".join(words) + "\n", encoding="ascii")
            try:
                result = send_vivado_command("RUN_SIM")
                self._send(200, {
                    "ok": True,
                    "message": f"Updated {PROGRAM_MEM} with {len(words)} word(s). Vivado bridge response: {result or 'simulation command sent.'}"
                })
            except OSError as exc:
                self._send(200, {
                    "ok": True,
                    "message": f"Updated {PROGRAM_MEM} with {len(words)} word(s), but Vivado GUI is not connected yet. In Vivado Tcl Console, run: source vivado_gui_bridge.tcl. Then click Update program.mem & Run Simulation again. Details: {exc}"
                })
        except Exception as exc:
            self._send(400, {"ok": False, "message": str(exc)})

    def log_message(self, fmt, *args):
        print("[HTTP]", fmt % args)

if __name__ == "__main__":
    print("RV321 -> Vivado local bridge")
    print(f"HTTP endpoint: http://{HOST}:{HTTP_PORT}")
    print(f"program.mem:   {PROGRAM_MEM}")
    print("Keep this terminal open while using the website. Press Ctrl+C to stop.")
    ThreadingHTTPServer((HOST, HTTP_PORT), Handler).serve_forever()
