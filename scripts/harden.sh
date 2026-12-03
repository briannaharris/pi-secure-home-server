#!/usr/bin/env bash
# Osiris hardening baseline for Raspberry Pi OS (Debian-based).
# Usage: sudo LAN_SUBNET=192.168.1.0/24 ./scripts/harden.sh
set -euo pipefail

REPO_DIR="$(cd "$(dirname "$0")/.." && pwd)"
TARGET_USER="${SUDO_USER:-}"
LAN_SUBNET="${LAN_SUBNET:-}"

say()  { printf '\n==> %s\n' "$*"; }
die()  { printf 'ERROR: %s\n' "$*" >&2; exit 1; }

[[ $EUID -eq 0 ]] || die "Run with sudo."
[[ -n "$TARGET_USER" && "$TARGET_USER" != "root" ]] || die "Run via sudo from your normal user, not as root."
[[ -n "$LAN_SUBNET" ]] || die "Set LAN_SUBNET, e.g. sudo LAN_SUBNET=192.168.1.0/24 $0"

# --- Lockout guard: require an SSH key before disabling passwords ---
USER_HOME="$(getent passwd "$TARGET_USER" | cut -d: -f6)"
AUTH_KEYS="$USER_HOME/.ssh/authorized_keys"
if [[ ! -s "$AUTH_KEYS" ]]; then
  die "No SSH key in $AUTH_KEYS. Install your key first (docs/02-hardening.md), then re-run."
fi

say "Updating packages"
apt-get update
DEBIAN_FRONTEND=noninteractive apt-get -y full-upgrade
DEBIAN_FRONTEND=noninteractive apt-get -y install ufw unattended-upgrades

say "Hardening sshd"
install -m 0644 "$REPO_DIR/configs/ssh/00-hardening.conf" /etc/ssh/sshd_config.d/00-hardening.conf
sshd -t || die "sshd config test failed; not restarting."
systemctl restart ssh

say "Configuring UFW (SSH from $LAN_SUBNET only)"
ufw default deny incoming
ufw default allow outgoing
ufw allow from "$LAN_SUBNET" to any port 22 proto tcp comment 'SSH from LAN'
ufw --force enable

say "Enabling systemd hardware watchdog"
install -d /etc/systemd/system.conf.d
install -m 0644 "$REPO_DIR/configs/systemd/watchdog.conf" /etc/systemd/system.conf.d/watchdog.conf
systemctl daemon-reexec
ls /dev/watchdog* >/dev/null 2>&1 || echo "WARN: no /dev/watchdog found; check your firmware config."

say "Disabling mDNS broadcast (avahi)"
systemctl disable --now avahi-daemon.service avahi-daemon.socket 2>/dev/null || true

say "Disabling Wi-Fi and Bluetooth radios"
command -v rfkill >/dev/null && { rfkill block wifi || true; rfkill block bluetooth || true; }

say "Enabling unattended security upgrades"
echo 'unattended-upgrades unattended-upgrades/enable_auto_updates boolean true' | debconf-set-selections
dpkg-reconfigure -f noninteractive unattended-upgrades

say "Done. Open a NEW terminal and confirm key login works before closing this one."
echo "Then run: ./scripts/check.sh"
