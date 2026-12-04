# Network Overview

## Infrastructure

The homelab consists of four AlmaLinux 9 virtual machines connected through a host-only network. `gateway01` provides the connection between the internal network and the home LAN.

| VM | Host-only IP | Role |
|---|---|---|
| `gateway01` | `192.168.56.10` | Gateway, firewall, NAT and Nginx |
| `infra01` | `192.168.56.11` | DNS, OpenLDAP and private CA |
| `server01` | `192.168.56.12` | Gunicorn and Flask application |
| `storage01` | `192.168.56.13` | NFSv4 shared storage |

## Network Configuration

| Network | Subnet | Purpose |
|---|---|---|
| Host-only | `192.168.56.0/24` | Internal service |
| Home LAN | `192.168.0.0/24` | Client access through `gateway01` |


## Service Relationships

- `gateway01` routes traffic, applies firewall rules and provides the HTTPS reverse proxy.
- `infra01` provides internal DNS, centralised identity and certificate services.
- `server01` hosts the Flask application under Gunicorn.
- `storage01` provides shared NFS storage to `server01`.

## Related Documentation

- [Network Architecture](architecture.md)