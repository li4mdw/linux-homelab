# Network Architecture

## Overview

The homelab uses a dedicated gateway to connect the internal host-only network to the home LAN. The gateway controls ingress, routes outbound traffic and provides the HTTPS entry point for hosted applications.

The four VMs have separate roles:

| VM | Host-only IP | Role |
|---|---|---|
| `gateway01` | `192.168.56.10` | Routing, firewall, NAT and Nginx |
| `infra01` | `192.168.56.11` | DNS, OpenLDAP and private CA |
| `server01` | `192.168.56.12` | Flask application and Gunicorn |
| `storage01` | `192.168.56.13` | NFSv4 |

## Network Layout

| Network | Subnet | Purpose |
|---|---|---|
| Host-only | `192.168.56.0/24` | Internal services and direct Windows host management |
| Home LAN | `192.168.0.0/24` | Client access through bridged `gateway01` |
| VirtualBox NAT | `10.0.2.0/24` | Retained for Vagrant compatibility; not the default route |

## Architecture

See [Network Architecture and Security Design](architecture.md) for the topology, ingress and egress flows, TLS termination, NAT and firewall boundaries.

## Service Relationships

- `gateway01` is the only VM connected to the home LAN.
- `infra01` provides DNS, centralised identity and certificate services.
- `server01` runs the Flask application under Gunicorn.
- `storage01` provides shared NFS storage to `server01`.
- Internal VMs use `gateway01` as their default route for outbound connectivity.

## Related Documentation

- [DNS](dns.md)
- [Nginx](nginx.md)
- [Certificate Authority](ca.md)
- [LDAP Server](../ldap/server.md)
- [NFS Server](../nfs/server.md)
- [Flask Application](../application/flask.md)
