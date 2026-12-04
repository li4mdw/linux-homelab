# Network Architecture

## Overview

The homelab consists of three AlmaLinux 9 virtual machines connected through a private host-only network.

## Network Layout

| VM | Hostname | IP Address | Services |
|---|---|---|---|
| `infra01` | `infra01.homelab.test` | `192.168.56.11` | DNS, OpenLDAP, Private CA |
| `server01` | `server01.homelab.test` | `192.168.56.12` | Nginx, Flask |
| `storage01` | `storage01.homelab.test` | `192.168.56.13` | NFS |

| Setting | Value |
|---|---|
| Network type | Host-only |
| Subnet | `192.168.56.0/24` |
| Domain | `homelab.test` |

## Service Relationships

- `infra01` provides DNS, centralised identity management and certificate services.
- `server01` hosts the web application.
- `storage01` provides shared storage to `server01`.

## Related Documentation

- [DNS](dns.md)
- [Nginx](nginx.md)
- [Certificate Authority](ca.md)
- [LDAP Server](../ldap/server.md)
- [NFS Server](../nfs/server.md)