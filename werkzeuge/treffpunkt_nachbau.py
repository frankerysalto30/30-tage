"""Nachgebauter Internet-Treffpunkt fuer Tests: ein kleiner ntfy-Dienst (HTTP) und ein STUN-Server (UDP).
Aufruf: python3 werkzeuge/treffpunkt_nachbau.py [Adresse] [HTTP-Port] [STUN-Port]"""
import http.server, json, queue, socket, struct, sys, threading
A = sys.argv[1] if len(sys.argv) > 1 else "127.0.0.1"; H = int(sys.argv[2]) if len(sys.argv) > 2 else 8099; S = int(sys.argv[3]) if len(sys.argv) > 3 else 3478
hoerer = {}
class D(http.server.BaseHTTPRequestHandler):
    protocol_version = "HTTP/1.1"
    def log_message(self, *a): pass
    def do_POST(self):
        t = self.path.strip("/"); d = self.rfile.read(int(self.headers["Content-Length"])).decode()
        for q in list(hoerer.get(t, [])): q.put({"event": "message", "topic": t, "message": d})
        self.send_response(200); self.send_header("Content-Length", "2"); self.end_headers(); self.wfile.write(b"{}")
    def do_GET(self):
        t = self.path.strip("/").split("/")[0]; q = queue.Queue(); hoerer.setdefault(t, []).append(q)
        self.send_response(200); self.send_header("Transfer-Encoding", "chunked"); self.end_headers(); d = {"event": "open", "topic": t}
        try:
            while True:
                b = (json.dumps(d) + "\n").encode(); self.wfile.write(b"%x\r\n%s\r\n" % (len(b), b)); self.wfile.flush()
                try: d = q.get(timeout=20)
                except queue.Empty: d = {"event": "keepalive", "topic": t}
        except OSError: hoerer[t].remove(q)
def stun():
    s = socket.socket(socket.AF_INET, socket.SOCK_DGRAM); s.bind((A, S))
    while True:
        d, (ip, p) = s.recvfrom(500)
        if len(d) < 20 or d[:2] != b"\0\1": continue
        x = struct.pack("!HHBBH", 0x20, 8, 0, 1, p ^ 0x2112) + bytes(a ^ b for a, b in zip(socket.inet_aton(ip), b"\x21\x12\xa4\x42"))
        s.sendto(b"\1\1" + struct.pack("!H", len(x)) + d[4:20] + x, (ip, p))
threading.Thread(target=stun, daemon=True).start(); http.server.ThreadingHTTPServer((A, H), D).serve_forever()
