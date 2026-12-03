# 02 — Hardening

`scripts/harden.sh` does everything below. This page explains each step so you can do it by hand.

> Keep one SSH session open the whole time. Test changes from a **second** terminal before closing the first.

## 1. SSH keys

On your **computer** (PowerShell or Bash):

```bash
ssh-keygen -t ed25519 -C "lab-pi"
```

Copy the public key to the Pi.

Linux/macOS:

```bash
ssh-copy-id pi-admin@<PI_IP>
```

Windows PowerShell (no `ssh-copy-id`):

```powershell
type $env:USERPROFILE\.ssh\id_ed25519.pub | ssh pi-admin@<PI_IP> "mkdir -p ~/.ssh && chmod 700 ~/.ssh && cat >> ~/.ssh/authorized_keys && chmod 600 ~/.ssh/authorized_keys"
```

Open a new terminal and confirm you log in **without** a password prompt.

## 2. Lock down sshd

Copy [`configs/ssh/00-hardening.conf`](../configs/ssh/00-hardening.conf) to `/etc/ssh/sshd_config.d/`. Debian reads that folder first, and the first value set wins.

```
PasswordAuthentication no
KbdInteractiveAuthentication no
PermitRootLogin no
PubkeyAuthentication yes
MaxAuthTries 3
X11Forwarding no
```

```bash
sudo sshd -t && sudo systemctl restart ssh
```

`sshd -t` prints nothing if the config is valid. Silence is success.

## 3. Firewall (UFW)

Allow SSH **before** enabling, or you lock yourself out.

```bash
sudo apt install -y ufw
sudo ufw default deny incoming
sudo ufw default allow outgoing
sudo ufw allow from <LAN_SUBNET> to any port 22 proto tcp
sudo ufw enable
sudo ufw status verbose
```

`<LAN_SUBNET>` is your home network, e.g. `192.168.1.0/24`.

## 4. Watchdog

A hung kernel = a "zombie" Pi that's powered on but unreachable. The hardware watchdog reboots it automatically.

Copy [`configs/systemd/watchdog.conf`](../configs/systemd/watchdog.conf) to `/etc/systemd/system.conf.d/`:

```ini
[Manager]
RuntimeWatchdogSec=15
RebootWatchdogSec=2min
```

```bash
sudo systemctl daemon-reexec
ls /dev/watchdog*        # should exist
```

systemd now feeds the hardware watchdog. If systemd stops responding for 15 seconds, the board resets.

## 5. Go quiet on the network

```bash
# stop broadcasting the hostname via mDNS
sudo systemctl disable --now avahi-daemon.service avahi-daemon.socket

# Ethernet only: radios off
sudo rfkill block wifi
sudo rfkill block bluetooth
```

After this, `lab-pi.local` stops working. Use the reserved IP.

## 6. Automatic security updates

```bash
sudo apt install -y unattended-upgrades
sudo dpkg-reconfigure -plow unattended-upgrades
```

## 7. Remote access: VPN only

Don't port-forward SSH or any service. Run WireGuard on the Pi or the router and reach everything through the tunnel. (WireGuard guide coming in phase two.)

## 8. Optional

- `fail2ban` for SSH brute-force noise (mostly relevant if anything is ever exposed)
- Put the Pi on its own VLAN or guest network if your router supports it

## Verify

```bash
./scripts/check.sh
```

Next: [03 — Docker](03-docker.md)
