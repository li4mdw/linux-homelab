# Linux Homelab

A seven-VM Linux environment built with AlmaLinux 9, Vagrant and VirtualBox. It runs a three-node K3s cluster alongside the core services I built first: a gateway, DNS, central identity, a private CA and shared storage.

The project covers the path from running an application as a systemd service to releasing it through GitOps, monitoring it and testing how it fails.

## Kubernetes Platform

| Area | Implementation |
|---|---|
| Cluster | Three K3s servers with embedded etcd |
| Pipeline | GitHub Actions builds the image, tests every endpoint and releases on merge |
| Delivery | Argo CD syncs from Git and reverts manual changes |
| Releases | Images pinned by digest, rolling updates gated by a readiness probe |
| Monitoring | Prometheus, Alertmanager and Grafana, with alerts for downtime and user-facing errors |

```text
Pull request -> Build and test -> Merge -> Push image -> Update manifest in Git -> Argo CD -> K3s
```

The application code, pipeline and manifests are in [`argo-practice`](https://github.com/li4mdw/argo-practice).

### Failure Testing

| Test | Result |
|---|---|
| Two of three nodes powered off | Cluster management stopped, but the application kept serving from the remaining node |
| Broken image, single replica | Outage until the change was reverted in Git |
| Same image, three replicas and a readiness probe | The rollout stopped and users saw no outage |

See [K3s Cluster](docs/kubernetes/k3s.md) for the full set of tests and lessons learned.

## Infrastructure

| VM | Host-only IP | Role |
|---|---|---|
| `gateway01` | `192.168.56.10` | Routing, firewall, NAT, Nginx and TLS termination |
| `infra01` | `192.168.56.11` | DNS, OpenLDAP and private CA |
| `server01` | `192.168.56.12` | Flask application under Gunicorn and systemd |
| `storage01` | `192.168.56.13` | NFS storage for application data and backups |
| `k3s01` to `k3s03` | `192.168.56.14` to `.16` | K3s cluster |

Only `gateway01` is connected to the home LAN. See [Network Architecture](docs/network/architecture.md) for the layout and traffic flows.

## Technologies

| Area | Tools |
|---|---|
| Platform | AlmaLinux 9, Vagrant, VirtualBox |
| Kubernetes | K3s, etcd, Traefik, Argo CD |
| CI and monitoring | GitHub Actions, Docker, Prometheus, Alertmanager, Grafana |
| Networking | firewalld, NetworkManager, Nginx, BIND |
| Identity and security | OpenLDAP, SSSD, OpenSSL private CA |
| Storage and operations | NFSv4, LVM, systemd, Bash, cron |

## Project Structure

| Path | Description |
|---|---|
| `Vagrantfile` | VM provisioning |
| `app/flask/` | Flask application source for `server01` |
| `scripts/`, `deploy/` | Health checks, backups and their schedules |
| `docs/kubernetes/` | K3s cluster |
| `docs/network/`, `docs/ldap/`, `docs/nfs/` | Core service configuration |
| `docs/application/`, `docs/operations.md` | Application deployment and scheduled operations |

## Getting Started

```bash
vagrant up
vagrant status
vagrant ssh k3s01
```

This creates all seven VMs. Services and K3s are configured separately.
