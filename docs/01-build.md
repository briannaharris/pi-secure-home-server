# 01 — Build

## Hardware

| Part | Notes |
| --- | --- |
| Raspberry Pi 5, 8 GB | 4 GB works for light loads |
| Official 27W USB-C PSU (5V/5A) | Underpowered supplies cause random instability |
| microSD, 32–128 GB, A2 | Boot media |
| USB SSD | Docker volumes and data; SD cards wear out |
| Active cooler | Plug the fan into the FAN header, not GPIO |
| Ethernet cable | Wired only; Wi-Fi gets disabled later |

## Flash the OS

1. Install Raspberry Pi Imager from https://www.raspberrypi.com/software/
2. Insert the microSD card.
3. Device: **Raspberry Pi 5**.
4. OS: **Raspberry Pi OS Lite (64-bit)**. No desktop = smaller attack surface.
5. Storage: your microSD card.
6. Open the OS customization settings and set:
   - Hostname: something neutral, e.g. `lab-pi` (don't put your name or purpose in it)
   - Username: not `pi`, e.g. `pi-admin`
   - A strong password (temporary; keys replace it later)
   - Locale and timezone
   - Enable SSH. If offered, choose **public-key only** and paste your public key.
7. Write the image. Eject safely.

## Assemble

1. SD card into the slot on the underside.
2. Cooler on the SoC (peel the film first). Fan cable into the FAN header.
3. Ethernet, then power last.

## First login

Wait about 60 seconds after power-on, then from your computer:

```bash
ssh pi-admin@lab-pi.local
```

If `.local` doesn't resolve (common on Windows), find the IP in your router's device list and use it:

```bash
ssh pi-admin@<PI_IP>
```

Accept the host key fingerprint the first time. If you later reflash and see a "host key changed" warning, clear the old entry:

```bash
ssh-keygen -R <PI_IP>
```

## Update

```bash
sudo apt update && sudo apt full-upgrade -y
sudo reboot
```

## Pin the IP

Create a DHCP reservation for the Pi in your router. A changing IP was one of the root causes of the incident in [05](05-incident-osiris-recovery.md).

Next: [02 — Hardening](02-hardening.md)
