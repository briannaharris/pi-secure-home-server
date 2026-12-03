# 04 — Demo Mode & OPSEC for Content

**Demonstrate concepts, not personal infrastructure.** Assume every screenshot will be zoomed in on.

## Never show

- Real IP addresses (`ip a`, `hostname -I`, `ip route`)
- MAC addresses (`ip link`)
- Real hostname (`hostnamectl`)
- Usernames, router admin pages, Wi-Fi names
- Your public IP, ISP, or anything that maps to your location

## Demo mode

Run [`scripts/demo-mode.sh`](../scripts/demo-mode.sh) **off camera** before recording. It:

1. Sets the hostname to `lab-pi`
2. Updates the `127.0.1.1` line in `/etc/hosts` to match
3. Sets a locally administered fake MAC (`02:aa:bb:cc:dd:ee`) on `eth0`
4. Prints the masked prompt line to paste into your shell
5. Clears the screen

```bash
sudo ./scripts/demo-mode.sh
export PS1="lab@raspi:~\$ "
clear
```

### Undo

```bash
sudo ./scripts/demo-mode.sh --restore
```

`--restore` puts the original hostname and `/etc/hosts` line back. A reboot also restores the real MAC.

> Changing the MAC drops your SSH session for a moment and may get a new DHCP lease. Do it with physical/console access or be ready to reconnect.

## Why `/etc/hosts` matters

Change the hostname without updating `/etc/hosts` and every `sudo` prints:

```
sudo: unable to resolve host lab-pi: Name or service not known
```

It's harmless, but ugly on camera and it can leak the old name. The fix is making the `127.0.1.1` line match the hostname.

## Placeholders

When you must show output you can't mask live, edit it in post:

`<PI_IP>` · `<LOCAL_IP>` · `<MAC_ADDRESS>` · `<HOSTNAME>`

Say on screen that identifiers are masked. It reads as credible, not evasive.

## Check your own info off camera

```bash
hostname -I          # IP
ip a                 # interfaces
ip link show eth0    # MAC
ip route             # gateway
```

`ipconfig /all` is a Windows command. Run it on your PC, not inside SSH.
