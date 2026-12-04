# Linux Homelab

A hands-on Linux system administration project built with AlmaLinux 9, Vagrant and VirtualBox.

The goal is to build a secure and robust multi-server environment that follows enterprise infrastructure practices. The lab covers centralised identity management, networking, storage, certificate management and application deployment.

## Infrastructure

| VM | IP Address | Role |
|---|---|---|
| `infra01` | `192.168.56.11` | OpenLDAP, DNS, Private CA |
| `server01` | `192.168.56.12` | Flask application, Nginx |
| `storage01` | `192.168.56.13` | NFS network storage |
| `gateway01` | Planned | Firewall, NAT, reverse proxy |

### Design

- **Infrastructure:** Centralised identity management, internal DNS and certificate authority.
- **Application:** Hosts application workloads separately from infrastructure services.
- **Storage:** Dedicated network storage, separated from application compute.
- **Network security:** Internal services are isolated from external clients. A dedicated gateway is planned to control incoming and outgoing traffic.

## Technologies

- **AlmaLinux 9** – Server operating system
- **Vagrant** – VM provisioning and management
- **VirtualBox** – Virtualisation
- **OpenLDAP / SSSD** – Centralised identity management
- **NFSv4** – Network storage
- **BIND** – Internal DNS
- **OpenSSL** – Private certificate authority
- **Nginx** – HTTPS and reverse proxy
- **Flask / systemd** – Application deployment and service management

## Project Structure

| Path | Description |
|---|---|
| `Vagrantfile` | VM definitions and provisioning |
| `app/flask/` | Flask application source |
| `docs/network/` | Network architecture, DNS, certificates and Nginx |
| `docs/ldap/` | LDAP server and client configuration |
| `docs/nfs/` | NFS server and client configuration |
| `docs/application/` | Application deployment |

## Getting Started

Start the lab:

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

See the `docs/` directory for architecture, configuration and implementation details.