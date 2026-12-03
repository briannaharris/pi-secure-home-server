#!/usr/bin/env bash
# Read-only audit of the Osiris baseline. Safe to run any time.
set -uo pipefail

pass=0; fail=0
ok()   { printf '  [PASS] %s\n' "$1"; pass=$((pass+1)); }
bad()  { printf '  [FAIL] %s\n' "$1"; fail=$((fail+1)); }
check(){ if eval "$2" >/dev/null 2>&1; then ok "$1"; else bad "$1"; fi; }

SSHD="$(sudo sshd -T 2>/dev/null)"

echo "SSH"
check "Password auth disabled"  "grep -qx 'passwordauthentication no' <<<\"\$SSHD\""
check "Root login disabled"     "grep -qx 'permitrootlogin no' <<<\"\$SSHD\""
check "Pubkey auth enabled"     "grep -qx 'pubkeyauthentication yes' <<<\"\$SSHD\""

echo "Firewall"
check "UFW active"              "sudo ufw status | grep -q 'Status: active'"
check "Default deny incoming"   "sudo ufw status verbose | grep -q 'deny (incoming)'"

echo "Resilience"
check "Watchdog configured"     "systemctl show -p RuntimeWatchdogUSec | grep -vq '=0$\|=infinity$'"
check "Unattended upgrades on"  "systemctl is-enabled unattended-upgrades"

echo "Network footprint"
check "Avahi (mDNS) off"        "! systemctl is-active --quiet avahi-daemon"
check "Wi-Fi blocked"           "! rfkill list wifi 2>/dev/null | grep -q 'Soft blocked: no'"

echo "Docker"
if command -v docker >/dev/null; then
  exposed="$(docker ps --format '{{.Names}} {{.Ports}}' | grep -E '0\.0\.0\.0:|\[::\]:' || true)"
  if [[ -z "$exposed" ]]; then ok "No containers published on all interfaces"
  else bad "Containers published on 0.0.0.0 (bypasses UFW):"; echo "$exposed" | sed 's/^/         /'; fi
else
  echo "  [SKIP] Docker not installed"
fi

echo
echo "Passed: $pass  Failed: $fail"
[[ $fail -eq 0 ]]
