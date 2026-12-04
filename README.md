# Linux Homelab

A multi-server Linux environment built with AlmaLinux 9, Vagrant and VirtualBox to practise system administration and infrastructure management.

The project focuses on networking, centralised identity management, shared storage, certificate management and application deployment.

## Infrastructure

| VM | IP Address | Role |
|---|---|---|
| `infra01` | `192.168.56.11` | DNS, OpenLDAP, Private CA |
| `server01` | `192.168.56.12` | Nginx, Flask |
| `storage01` | `192.168.56.13` | NFS |

## Technologies

- AlmaLinux 9
- Vagrant and VirtualBox
- OpenLDAP and SSSD
- Internal DNS
- OpenSSL
- Nginx
- Flask and systemd
- NFSv4

## Project Structure

| Path | Description |
|---|---|
| `Vagrantfile` | VM provisioning |
| `app/flask/` | Flask application source |
| `docs/network/` | Network, DNS, Nginx and CA documentation |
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

See the `docs/` directory for service configuration and implementation details.