#!/bin/sh
set -eu

[ "$(id -u)" -eq 0 ] || {
    echo "Run with sudo." >&2
    exit 1
}

here=$(CDPATH= cd -- "$(dirname -- "$0")" && pwd)
label=local.localsend-hosts-sync

launchctl bootout "system/$label" 2>/dev/null || true
install -d -o root -g wheel -m 755 /usr/local/libexec
install -o root -g wheel -m 755 "$here/localsend-hosts-sync.py" "/usr/local/libexec/localsend-hosts-sync"
install -o root -g wheel -m 644 "$here/$label.plist" "/Library/LaunchDaemons/$label.plist"
launchctl bootstrap system "/Library/LaunchDaemons/$label.plist"
launchctl kickstart -k "system/$label"

echo "Installed and started $label."
echo "Log: /var/log/localsend-hosts-sync.log"
