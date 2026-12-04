# Network Architecture

## Overview

The homelab is a four-VM Linux environment built around a dedicated gateway. The gateway separates the home LAN from the internal host-only network, controls traffic between the two and provides the public-facing entry point for hosted applications.

The design separates network access, application compute, identity services and storage. Internal services are not exposed directly to the home LAN. Requests to the web application enter through Nginx on `gateway01`, while outbound traffic from internal VMs is routed and NATed through the same gateway.

## Infrastructure

| VM | Host-only IP | Role |
|---|---|---|
| `gateway01` | `192.168.56.10` | Routing, firewall, NAT, Nginx and TLS termination |
| `infra01` | `192.168.56.11` | DNS, OpenLDAP and private certificate authority |
| `server01` | `192.168.56.12` | Flask application served by Gunicorn |
| `storage01` | `192.168.56.13` | NFSv4 shared storage |

### Network interfaces

| Network | Subnet | Purpose |
|---|---|---|
| Host-only | `192.168.56.0/24` | VM-to-VM communication and Windows host management |
| Home LAN | `192.168.0.0/24` | Client access through the gateway's bridged interface |
| VirtualBox NAT | `10.0.2.0/24` | Retained for Vagrant compatibility; not used as the VM default route |

`gateway01` connects to all three networks. The other VMs connect to the host-only and VirtualBox NAT networks. Their NAT interfaces are configured not to install a default route. Internal VM traffic therefore uses `gateway01` as its default gateway.

The gateway's bridged address is currently `192.168.0.128`, with the home router at `192.168.0.1`. This address is supplied by DHCP and should be reserved on the router if a stable client-facing address is required.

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
      | HTTPS redirect / TLS termination
      |
      | HTTP :5000 (host-only network)
      v
server01 — Gunicorn
      |
      v
Flask application
```

- `app.homelab.test` resolves to the gateway's home LAN address.
- Port 80 is used only to redirect clients to HTTPS.
- Nginx on `gateway01` terminates the client TLS connection using a certificate issued by the Homelab CA.
- Nginx proxies requests to Gunicorn on `server01` at `192.168.56.12:5000`.
- Gunicorn serves the Flask application. Nginx on `server01` is installed but disabled.

TLS protects the client-to-gateway connection. The gateway-to-Gunicorn connection uses HTTP over the isolated host-only network; this is a separate, unencrypted backend hop rather than end-to-end TLS.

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
      v
Home router
192.168.0.1
      |
      v
Internet
```

The `int-to-ext` firewalld policy permits forwarding from the host-only/internal zone to the external/home-LAN zone. Masquerading translates internal source addresses to the gateway's bridged address. Return traffic is handled by the connection state.

The other VMs do not use their VirtualBox NAT adapters as default routes.

### Internal service traffic

- DNS queries go to `infra01` at `192.168.56.11`.
- LDAP clients connect to OpenLDAP on `infra01` using StartTLS.
- `server01` mounts the NFSv4 export from `storage01` over TCP 2049.
- Windows host management uses direct SSH connections to each VM's host-only address. `gateway01` is not used as an SSH bastion.

## Security Design

### Ingress controls

- Only `gateway01` is bridged onto the home LAN.
- The gateway's external firewalld zone permits HTTP and HTTPS. SSH is not exposed on that interface.
- HTTP is redirected to HTTPS by Nginx.
- Internal VMs are not directly exposed to the home LAN.
- The `server01` firewall permits Gunicorn TCP 5000 only from `gateway01` (`192.168.56.10`). The application port is not open to other clients.
- NFS access is restricted to `server01`; the export also uses `root_squash`.
- LDAP and DNS firewall access is restricted to the host-only subnet.

### Egress and forwarding controls

- IPv4 forwarding is enabled only to allow the gateway to route internal traffic.
- The active `int-to-ext` policy permits forwarding from the internal zone to the external zone.
- No matching external-to-internal forwarding policy is configured. New inbound connections are not intended to be forwarded into the host-only network.
- Masquerading is enabled on the gateway's external zone so internal VMs can reach external networks without being directly addressed from the home LAN.
- The gateway's VirtualBox NAT interface is assigned to the drop zone and is not used as its default route.

### Management access

The host-only network is also the management plane. The Windows host can SSH directly to each VM using its host-only IP. This is intentional and avoids routing administrative access through the application gateway.

### Trust and certificates

The private Homelab CA is held on `infra01`. It issues the certificate used by gateway Nginx for `app.homelab.test`. The CA private key remains on `infra01`; only the required service certificate and key are installed on the gateway. Clients must trust the Homelab CA to validate the application certificate without warnings.

## Security Boundaries

The application is reachable from the home LAN, not directly from the public internet. No internet router port forwarding is part of this design. The gateway is the only intended LAN-facing entry point, while the host-only network carries management and internal service traffic.

This is a segmented homelab design, not a claim that every internal VM is mutually isolated. The host-only subnet permits required east-west service communication, and the Windows host retains direct management access to the VMs.

## Related Documentation

- [DNS](dns.md)
- [Nginx](nginx.md)
- [Certificate Authority](ca.md)
- [OpenLDAP Server](../ldap/server.md)
- [NFS Server](../nfs/server.md)
- [Flask Application](../application/flask.md)
