# 05 — Incident Write-up: The Zombie Pi

| | |
| --- | --- |
| System | Osiris (Raspberry Pi, headless, Raspberry Pi OS) |
| Client | Windows → PowerShell → SSH → Bash |
| Network | Consumer ISP router, dynamic DHCP |
| Outcome | Recovered without reflash; hardened |

## Summary

After several days unattended, Osiris stopped answering SSH reliably. Connections timed out, correct passwords were rejected, and the router listed the device as "Idle". Root causes were a partially hung system, a drifting DHCP address, stale SSH/ARP state, and Linux commands run in the wrong shell. Recovery used root recovery mode (`init=/bin/bash`) to reset credentials while preserving configs and logs. A watchdog, key-only SSH and a default-deny firewall now form the baseline.

## Symptoms

- `ssh: connect to host <PI_IP> port 22: Connection timed out`
- Password prompt sometimes appeared, then rejected the correct password
- Router UI: device "Idle"
- `osiris.local` intermittently unresolvable from Windows
- Pi's IP changed between attempts

## Diagnosis

### Discovery

From Windows PowerShell:

```powershell
arp -a
ping <PI_IP>
Test-NetConnection <PI_IP> -Port 22
```

### Reading the failure

| Message | Meaning | Layer |
| --- | --- | --- |
| Connection timed out | No reply at all | Power, network, hung/half-booted host |
| Connection refused | Host up, nothing on port 22 | sshd not running |
| Connection reset | Remote dropped the connection | Resource exhaustion, daemon crash |
| Permission denied | sshd up and talking | Credentials, keys |

Timeouts on the **correct** IP that persisted across credential changes meant authentication was not the primary fault.

### Contributing factors

1. **Zombie state.** Powered and on the network, but not servicing requests after long uptime. No watchdog to recover it.
2. **DHCP drift.** The IP changed; some attempts hit a stale address.
3. **mDNS on Windows.** `.local` resolution is inconsistent on Windows without extra services.
4. **Wrong shell.** `sudo`, `apt` and `systemctl` were run in PowerShell, producing errors that looked like Pi problems. A typo (`systemct1`) added noise.
5. **Router abstraction.** "Idle" reflects traffic volume, not health.

## Recovery decision

| Option | Impact | Chosen |
| --- | --- | --- |
| Soft reboot | Low; may not fix auth | Tried |
| Hard power cycle | Low; SD corruption risk | Tried |
| Root recovery mode | Medium; preserves configs/logs | **Yes** |
| Full reflash | High; erases evidence and config | No |

## Root recovery procedure

Requires physical access to the SD card.

1. Power off. Put the SD card in another computer.
2. Open `cmdline.txt` on the boot partition. Append ` init=/bin/bash` to the end of the **single** line.
3. Boot the Pi with a keyboard and monitor attached. It drops to a root shell, filesystem read-only.
4. `mount -o remount,rw /`
5. `passwd <user>`
6. `sync`
7. Power off. Remove ` init=/bin/bash` from `cmdline.txt`.
8. Boot normally. Test SSH from a **fresh** terminal.

Gotchas:

- Skipping step 4 makes `passwd` fail because `/` is read-only.
- Forgetting step 7 leaves the Pi booting into recovery forever.

> This is also why physical security matters: anyone with the SD card can do this. Disk encryption is the mitigation for high-risk setups.

## Hardening applied

- Key-only SSH, root login off ([02](02-hardening.md))
- UFW default-deny, SSH from LAN only
- systemd hardware watchdog
- DHCP reservation
- Avahi off, radios off
- Unattended security upgrades

## Lessons

1. Read the error class before changing anything.
2. The prompt (`PS C:\>` vs `user@host:~$`) defines where a command runs.
3. Router dashboards are advisory.
4. Prefer repair over rebuild when you want to know what happened.
5. Headless boxes need a watchdog.
6. Linux success is often silent.
