# Linux Homelab

A hands-on Linux system administration lab built with AlmaLinux 9, Vagrant and VirtualBox.

The project provides an isolated multi-VM environment for practising Linux administration, networking, identity management, storage and service deployment.

## Infrastructure

| VM | IP Address | Role |
|---|---|---|
| `infra01` | `192.168.56.11` | Infrastructure services (LDAP) |
| `server01` | `192.168.56.12` | Application server (Flask / Nginx) |
| `storage01` | `192.168.56.13` | Network storage (NFS) |

## Project Structure

| Path | Description |
|---|---|
| `Vagrantfile` | Defines and provisions the virtual machines |
| `docs/network/` | Network configuration and topology |
| `docs/ldap/` | LDAP server and client configuration |
| `docs/nfs/` | NFS server and client configuration |

## Technologies

- **AlmaLinux 9** – Linux server operating system
- **Vagrant** – VM provisioning and management
- **VirtualBox** – Virtualisation platform
- **OpenLDAP / SSSD** – Centralised identity management
- **NFSv4** – Shared network storage

## Getting Started

Start the lab from the project directory:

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

See the `docs/` directory for service configuration and network documentation.