# 03 — Docker

## Install

The convenience script is official, but read it before piping it to a shell:

```bash
curl -fsSL https://get.docker.com -o get-docker.sh
less get-docker.sh
sudo sh get-docker.sh
```

Let your user run Docker without `sudo`:

```bash
sudo usermod -aG docker $USER
```

Log out and back in, then verify:

```bash
docker --version
docker compose version
docker run --rm hello-world
sudo systemctl status docker
```

> The `docker` group is effectively root. Only add users you'd give `sudo` to.

## The UFW gotcha

**Docker's published ports bypass UFW.** Docker writes its own iptables rules, so `ports: "8080:80"` is reachable from your LAN even when UFW says `deny incoming`.

Safe patterns:

| Instead of | Use | Reachable from |
| --- | --- | --- |
| `"9443:9443"` | `"127.0.0.1:9443:9443"` | The Pi only (reach it via SSH tunnel) |
| `"9443:9443"` | `"<WG_IP>:9443:9443"` | VPN clients only |
| a published port | no `ports:` + an internal network | Other containers only |

Reach a localhost-only service from your computer with an SSH tunnel:

```bash
ssh -L 9443:127.0.0.1:9443 pi-admin@<PI_IP>
# then open https://localhost:9443
```

## Isolated networks

```bash
docker network create --internal secure_net
```

Containers on an `--internal` network can talk to each other but have no route out and no published ports. Put databases and backends here.

## Stacks in this repo

| Stack | Path | Exposure |
| --- | --- | --- |
| Portainer | [`docker/portainer`](../docker/portainer) | localhost only |
| Asterisk PBX (WIP) | [`docker/asterisk`](../docker/asterisk) | host network, firewall to WireGuard only |

Planned: Pi-hole, Vaultwarden, Watchtower (or manual `docker compose pull` for control over updates).

## Store data on the SSD

Keep volumes off the SD card. Mount the SSD (e.g. `/srv`) and point compose volumes there.

Next: [04 — Demo mode / OPSEC](04-demo-mode-opsec.md)
