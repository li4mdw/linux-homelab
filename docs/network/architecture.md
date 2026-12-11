# Network Architecture

## Overview

The homelab is a four-VM Linux environment built around a dedicated gateway. The gateway separates the home LAN from the internal host-only network, controls traffic between the two and provides the entry point for hosted applications.

The design separates network access, application, identity and storage services. Internal services are not exposed directly to the home LAN. Requests to the web application enter through Nginx on `gateway01`, while outbound traffic from internal VMs is routed and NATed through the same gateway.

## Infrastructure

| VM          | Host-only IP    | Role                                              |
| ----------- | --------------- | ------------------------------------------------- |
| `gateway01` | `192.168.56.10` | Routing, firewall, NAT, Nginx and TLS termination |
| `infra01`   | `192.168.56.11` | DNS, OpenLDAP and private certificate authority   |
| `server01`  | `192.168.56.12` | Flask application served by Gunicorn              |
| `storage01` | `192.168.56.13` | NFSv4 shared storage                              |

### Network interfaces

| Network        | Subnet            | Purpose                                               |
| -------------- | ----------------- | ----------------------------------------------------- |
| Host-only      | `192.168.56.0/24` | Internal communication and management                 |
| Home LAN       | `192.168.0.0/24`  | Client access through the gateway's bridged interface |
| VirtualBox NAT | `10.0.2.0/24`     | Gateway internet access through VirtualBox NAT        |

## Traffic Flow

### Ingress — application access

Home LAN clients access the application through the gateway:

```text
Home LAN client
      |
      | HTTP :80 / HTTPS :443
      v
gateway01 — Nginx
      |
      | HTTP :5000 (host-only network)
      v
server01 — Gunicorn
      |
      v
Flask application
```

- `app.homelab.test` resolves to the gateway's home LAN address.
- Port 80 redirects clients to HTTPS.
- Nginx on `gateway01` terminates the client TLS connection.
- Nginx proxies requests to Gunicorn on `server01` at `192.168.56.12:5000`.
- Gunicorn serves the Flask application.

TLS protects the client-to-gateway connection. The gateway-to-Gunicorn connection uses HTTP over the isolated host-only network, rather than end-to-end TLS.

### Egress — outbound connectivity

Internal VMs use the gateway for internet access:

```text
Internal VM
192.168.56.x
     |
     | Default route: 192.168.56.10
     v
gateway01
     |
     | IP forwarding + source NAT (masquerade)
     |
     | eth0: 10.0.2.15
     v
VirtualBox NAT
10.0.2.2
     |
     v
Internet

The `int-to-ext` firewalld policy permits forwarding from the host-only/internal zone to the external zone. Masquerading translates internal source addresses to the gateway's VirtualBox NAT address. 

The gateway uses its VirtualBox NAT interface for internet access. The bridged interface is retained for home-LAN connectivity, but is not used as the default route because internet access through the bridged adapter was too slow during testing.

The other VMs do not use their VirtualBox NAT adapters as default routes.

### Internal service traffic

- DNS queries go to `infra01` at `192.168.56.11`.
- LDAP clients connect to OpenLDAP on `infra01` using StartTLS.
- `server01` mounts the NFSv4 export from `storage01` over TCP 2049.

## Security Design

### Network access controls

- Only `gateway01` is bridged onto the home LAN.
- The gateway's external firewalld zone permits HTTP and HTTPS. SSH is not exposed on that interface.
- The gateway's NAT interface is assigned to the `drop` zone.
- The `server01` firewall permits Gunicorn TCP 5000 only from `gateway01` (`192.168.56.10`).
- LDAP and DNS firewall access is restricted to the host-only subnet.
- NFS access is restricted to `server01`, with `root_squash` enabled on the export.

### Forwarding controls

- IPv4 forwarding is enabled on `gateway01` to support routing between networks.
- The active `int-to-ext` policy permits forwarding from the internal zone to the external zone, which provides internet access through the gateway's VirtualBox NAT interface.

## Security Boundaries

The application is reachable from the home LAN, not directly from the public internet. No internet router port forwarding is part of this design.

The host-only network provides internal service communication and management access. This is a segmented design, not complete isolation between VMs: required east-west communication is permitted, and the Windows host retains direct access to the internal network.

## Related Documentation

- [Network Overview](network.md)
- [DNS](dns.md)
- [Nginx](nginx.md)
- [Certificate Authority](ca.md)
- [OpenLDAP Server](../ldap/server.md)
- [NFS Server](../nfs/server.md)
- [Flask Application](../application/flask.md)
