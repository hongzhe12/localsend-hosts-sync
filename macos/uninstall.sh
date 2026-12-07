#!/bin/sh
set -eu

[ "$(id -u)" -eq 0 ] || {
    echo "Run with sudo." >&2
    exit 1
}

label=local.localsend-hosts-sync

launchctl bootout "system/$label" 2>/dev/null || true
rm -f "/Library/LaunchDaemons/$label.plist" "/usr/local/libexec/localsend-hosts-sync"

echo "Service removed. Log retained at /var/log/localsend-hosts-sync.log."
