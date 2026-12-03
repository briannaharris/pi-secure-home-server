#!/usr/bin/env bash
# Temporary identity masking for screenshots and recordings.
# Usage: sudo ./scripts/demo-mode.sh            # enter demo mode
#        sudo ./scripts/demo-mode.sh --restore  # restore hostname (reboot restores MAC)
set -euo pipefail

DEMO_HOST="${DEMO_HOST:-lab-pi}"
DEMO_MAC="${DEMO_MAC:-02:aa:bb:cc:dd:ee}"   # 02: = locally administered
IFACE="${IFACE:-eth0}"
STATE="/root/.demo-mode-hostname"

[[ $EUID -eq 0 ]] || { echo "Run with sudo." >&2; exit 1; }

set_host() {
  hostnamectl set-hostname "$1"
  if grep -q '^127\.0\.1\.1' /etc/hosts; then
    sed -i "s/^127\.0\.1\.1.*/127.0.1.1\t$1/" /etc/hosts
  else
    printf '127.0.1.1\t%s\n' "$1" >> /etc/hosts
  fi
}

if [[ "${1:-}" == "--restore" ]]; then
  [[ -f "$STATE" ]] || { echo "No saved hostname; nothing to restore."; exit 0; }
  set_host "$(cat "$STATE")"
  rm -f "$STATE"
  echo "Hostname restored. Reboot to restore the real MAC."
  exit 0
fi

[[ -f "$STATE" ]] || hostname > "$STATE"
set_host "$DEMO_HOST"

echo "Changing $IFACE MAC (SSH may drop briefly)..."
ip link set "$IFACE" down
ip link set "$IFACE" address "$DEMO_MAC"
ip link set "$IFACE" up

clear
echo "Demo mode on: hostname=$DEMO_HOST mac=$DEMO_MAC"
echo 'Now run in your shell:  export PS1="lab@raspi:~\$ "; clear'
