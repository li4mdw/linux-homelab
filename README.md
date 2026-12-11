# Linux Homelab

A multi-server Linux environment built with AlmaLinux 9, Vagrant and VirtualBox to practise system administration and infrastructure management.

The project focuses on network segmentation, gateway routing, firewall policy, centralised identity, certificate management, shared storage and application deployment.

## Infrastructure

| VM | Host-only IP | Role |
|---|---|---|
| `gateway01` | `192.168.56.10` | Gateway, firewall, internet NAT, bridged home-LAN access, Nginx and TLS termination |
| `infra01` | `192.168.56.11` | DNS, OpenLDAP and private CA |
| `server01` | `192.168.56.12` | Gunicorn and Flask application |
| `storage01` | `192.168.56.13` | Dedicated NFS storage for app data + backups |

## Technologies

- AlmaLinux 9
- Vagrant and VirtualBox
- Linux networking, firewalld and NetworkManager
- Nginx and TLS
- BIND DNS
- OpenLDAP and SSSD
- OpenSSL private certificate authority
- Flask, Gunicorn and systemd
- NFSv4

## Project Structure

| Path | Description |
|---|---|
| `Vagrantfile` | VM provisioning |
| `app/flask/` | Flask application source |
| `docs/network/` | Network architecture, DNS, Nginx and CA documentation |
| `docs/ldap/` | LDAP server and client configuration |
| `docs/nfs/` | NFS server and client configuration |
| `docs/application/` | Application deployment |

## Getting Started

Start the virtual machines:

```bash
vagrant up
```

Connect to a VM:

```bash
vagrant ssh infra01
```

Check VM status:

```bash
vagrant status
```

See the `docs/` directory for service configurations. Start with [Network Architecture](docs/network/architecture.md) for the network layout and traffic flows.
