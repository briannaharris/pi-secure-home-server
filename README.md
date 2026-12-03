# Osiris — Secure Raspberry Pi Home Server

A headless Raspberry Pi 5 home server, built secure-by-default, broken in a real incident, recovered without a reflash, and hardened so it doesn't happen again.

> All IPs, MACs, hostnames and usernames in this repo are placeholders (`<PI_IP>`, `lab-pi`, `pi-admin`). Real identifiers are never published.

## What's in here

| Path | What it is |
| --- | --- |
| [`docs/01-build.md`](docs/01-build.md) | Hardware, OS image, first boot, first SSH login |
| [`docs/02-hardening.md`](docs/02-hardening.md) | SSH keys, firewall, watchdog, network quieting, updates |
| [`docs/03-docker.md`](docs/03-docker.md) | Docker install, the UFW bypass gotcha, safe compose patterns |
| [`docs/04-demo-mode-opsec.md`](docs/04-demo-mode-opsec.md) | Masking identifiers before you screenshot or record |
| [`docs/05-incident-osiris-recovery.md`](docs/05-incident-osiris-recovery.md) | Incident write-up: the "zombie Pi", diagnosis, root recovery |
| [`scripts/harden.sh`](scripts/harden.sh) | Applies the hardening baseline (with lockout safety checks) |
| [`scripts/check.sh`](scripts/check.sh) | Read-only audit: what's hardened and what isn't |
| [`scripts/demo-mode.sh`](scripts/demo-mode.sh) | Temporary fake hostname / MAC / prompt for content |
| [`configs/`](configs) | sshd drop-in, systemd watchdog config |
| [`docker/`](docker) | Compose files: Portainer (localhost-only), Asterisk PBX (VPN-only, WIP) |

## Stack

- Raspberry Pi 5 (8 GB), active cooler, Ethernet, USB SSD for data
- Raspberry Pi OS Lite (64-bit), headless
- Windows client → PowerShell → SSH → Bash
- Docker + Compose
- UFW, key-only SSH, hardware watchdog, unattended security upgrades
- Remote access: WireGuard only (no port forwarding)

## Quick start

```bash
# on the Pi, after your SSH key works (see docs/02-hardening.md)
git clone https://github.com/<you>/pi-secure-home-server.git
cd pi-secure-home-server
sudo LAN_SUBNET=<your-lan>/24 ./scripts/harden.sh
./scripts/check.sh
```

`harden.sh` refuses to disable password login unless your user already has an SSH key installed.

## Baseline

- [x] Key-only SSH, root login disabled
- [x] UFW default-deny, SSH allowed from LAN only
- [x] Hardware watchdog (auto-reboot on kernel hang)
- [x] mDNS (Avahi) off, Wi-Fi/Bluetooth off
- [x] Automatic security updates
- [x] Docker ports bound to localhost/VPN, never `0.0.0.0`
- [ ] WireGuard server on the Pi
- [ ] Pi-hole + Vaultwarden behind VPN
- [ ] Asterisk PBX over WireGuard
- [ ] fail2ban + ntopng monitoring

## Key lessons

1. **Timeout ≠ refused ≠ denied.** Each points at a different layer. Read the error before resetting anything.
2. **Your prompt is your context.** `PS C:\>` is Windows. `user@host:~$` is the Pi.
3. **Router dashboards are hints.** "Idle" means low traffic, not healthy.
4. **Repair before reflash.** Reflashing destroys the evidence.
5. **Docker bypasses UFW.** Published ports are open no matter what UFW says.

## Write-up

Full story on Substack: [SUBSTACK LINK]

## License

MIT
