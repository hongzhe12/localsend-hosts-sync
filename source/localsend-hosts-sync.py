import socket
import json
import re
from pathlib import Path

GROUP = "224.0.0.167"
PORT = 53317
HOSTS = Path(r"C:\Windows\System32\drivers\etc\hosts")

sock = socket.socket(socket.AF_INET, socket.SOCK_DGRAM, socket.IPPROTO_UDP)
sock.setsockopt(socket.SOL_SOCKET, socket.SO_REUSEADDR, 1)
sock.bind(("", PORT))
sock.setsockopt(
    socket.IPPROTO_IP,
    socket.IP_ADD_MEMBERSHIP,
    socket.inet_aton(GROUP) + socket.inet_aton("0.0.0.0")
)

print(f"正在监听 LocalSend：{GROUP}:{PORT}", flush=True)

while True:
    data, addr = sock.recvfrom(65535)

    try:
        msg = json.loads(data.decode("utf-8"))
        if msg.get("announce") is not True:
            continue

        ip = addr[0]
        alias = msg.get("alias", "unknown")
        fingerprint = msg.get("fingerprint", "")
        hostname = "localsend-" + re.sub(r"[^a-zA-Z0-9-]", "", fingerprint[:12])

        if not fingerprint:
            hostname = "localsend-" + re.sub(r"[^a-zA-Z0-9-]", "-", alias.lower()).strip("-")

        target_line = f"{ip}\t{hostname}\t# {hostname}"
        lines = HOSTS.read_text(encoding="utf-8").splitlines()
        matching_lines = [
            line for line in lines
            if line.rstrip().endswith("# " + hostname)
        ]

        if len(matching_lines) == 1 and matching_lines[0].rstrip() == target_line:
            continue

        lines = [line for line in lines if line not in matching_lines]
        lines.append(target_line)
        HOSTS.write_text("\n".join(lines) + "\n", encoding="utf-8")

        print(f"更新 hosts：{ip} -> {hostname}（{alias}）", flush=True)

    except (UnicodeDecodeError, json.JSONDecodeError):
        pass
