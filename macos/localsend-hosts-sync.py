#!/usr/bin/env python3
import json
import os
import re
import socket
from datetime import datetime
from pathlib import Path

GROUP, PORT = "224.0.0.167", 53317
HOSTS = Path(os.environ.get("LOCALSEND_HOSTS", "/etc/hosts"))

sock = socket.socket(socket.AF_INET, socket.SOCK_DGRAM, socket.IPPROTO_UDP)
sock.setsockopt(socket.SOL_SOCKET, socket.SO_REUSEADDR, 1)
sock.setsockopt(socket.SOL_SOCKET, socket.SO_REUSEPORT, 1)
sock.bind(("", PORT))
sock.setsockopt(
    socket.IPPROTO_IP,
    socket.IP_ADD_MEMBERSHIP,
    socket.inet_aton(GROUP) + socket.inet_aton("0.0.0.0"),
)
print(f"Listening on {GROUP}:{PORT}", flush=True)

while True:
    data, (ip, _) = sock.recvfrom(65535)
    try:
        message = json.loads(data.decode("utf-8"))
    except (UnicodeDecodeError, json.JSONDecodeError):
        continue
    if message.get("announce") is not True:
        continue

    fingerprint = re.sub(r"[^a-zA-Z0-9-]", "", str(message.get("fingerprint", "")))
    alias = re.sub(r"[^a-z0-9-]", "-", str(message.get("alias", "unknown")).lower()).strip("-")
    hostname = "localsend-" + (fingerprint[:12].strip("-") or alias[:12] or "unknown")
    target = f"{ip}\t{hostname}\t# {hostname}"
    lines = HOSTS.read_text(encoding="utf-8").splitlines()
    old = [line for line in lines if line.rstrip().endswith(f"# {hostname}")]
    if old == [target]:
        continue

    HOSTS.write_text(
        "\n".join([line for line in lines if line not in old] + [target]) + "\n",
        encoding="utf-8",
    )
    print(f"{datetime.now():%Y-%m-%d %H:%M:%S} Updated hosts: {ip} -> {hostname}", flush=True)
