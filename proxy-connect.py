#!/usr/bin/env python3
"""SSH ProxyCommand: HTTP CONNECT через egress-прокси из https_proxy.
Использование: proxy-connect.py %h %p"""
import base64, os, socket, sys, threading
from urllib.parse import urlparse, unquote

host, port = sys.argv[1], int(sys.argv[2])
proxy = urlparse(os.environ.get("https_proxy") or os.environ.get("HTTPS_PROXY") or "")
if not proxy.hostname:
    s = socket.create_connection((host, port))
    rest = b""
else:
    s = socket.create_connection((proxy.hostname, proxy.port or 3128))
    req = f"CONNECT {host}:{port} HTTP/1.1\r\nHost: {host}:{port}\r\n"
    if proxy.username:
        cred = f"{unquote(proxy.username)}:{unquote(proxy.password or '')}"
        req += "Proxy-Authorization: Basic " + base64.b64encode(cred.encode()).decode() + "\r\n"
    s.sendall((req + "\r\n").encode())
    buf = b""
    while b"\r\n\r\n" not in buf:
        chunk = s.recv(4096)
        if not chunk:
            sys.exit("proxy closed connection")
        buf += chunk
    status = buf.split(b"\r\n", 1)[0].decode(errors="replace")
    if " 200 " not in status:
        sys.exit(f"proxy CONNECT failed: {status}")
    rest = buf.split(b"\r\n\r\n", 1)[1]

def pump_in():
    try:
        while True:
            data = os.read(0, 65536)
            if not data:
                break
            s.sendall(data)
    except OSError:
        pass
    try:
        s.shutdown(socket.SHUT_WR)
    except OSError:
        pass

threading.Thread(target=pump_in, daemon=True).start()
try:
    if rest:
        os.write(1, rest)
    while True:
        data = s.recv(65536)
        if not data:
            break
        os.write(1, data)
except OSError:
    pass
