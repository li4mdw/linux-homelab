# Linux Homelab

A multi-server Linux environment built with AlmaLinux 9, Vagrant and VirtualBox to practise system administration, infrastructure management and Kubernetes.

The project focuses on network segmentation, gateway routing, firewall policy, centralised identity, certificate management, shared storage and application deployment. A three-node K3s cluster extends it with GitOps releases, monitoring and failure testing.

## Infrastructure

| VM | Host-only IP | Role |
|---|---|---|
| `gateway01` | `192.168.56.10` | Gateway, firewall, internet NAT, bridged home-LAN access, Nginx and TLS termination |
| `infra01` | `192.168.56.11` | DNS, OpenLDAP and private CA |
| `server01` | `192.168.56.12` | Gunicorn and Flask application |
| `storage01` | `192.168.56.13` | Dedicated NFS storage for app data + backups |
| `k3s01` | `192.168.56.14` | K3s server and etcd member |
| `k3s02` | `192.168.56.15` | K3s server and etcd member |
| `k3s03` | `192.168.56.16` | K3s server and etcd member |

The Flask application runs in two ways: as a systemd service on `server01` behind Nginx, and as containers on the K3s cluster behind Traefik.

## Kubernetes Platform

| Area | Implementation |
|---|---|
| Cluster | Three K3s servers with embedded etcd, designed to tolerate the loss of one node |
| Delivery | Argo CD syncs from Git, with self-healing and pruning |
| Pipeline | GitHub Actions builds the image, tests every endpoint and releases on merge |
| Releases | Images pinned by digest, rolling updates gated by a readiness probe, rollback by reverting a commit |
| Monitoring | Prometheus, Alertmanager and Grafana, with alerts for downtime and user-facing errors |

```text
Pull request -> Build and test -> Merge -> Push image -> Update manifest in Git -> Argo CD -> K3s
```

The application code, pipeline and Kubernetes manifests are in [`argo-practice`](https://github.com/li4mdw/argo-practice).

### Failure Testing

| Test | Result |
|---|---|
| Two of three nodes powered off | Cluster management stopped, but the application on the remaining node kept serving |
| Broken image released with one replica and no health check | Outage until the change was reverted in Git |
| Same image with three replicas and a readiness probe | Rollout stopped and the existing Pods kept serving |
| Bug in an untested endpoint | Reached the cluster. The pipeline now tests every endpoint |

See [K3s Cluster](docs/kubernetes/k3s.md) for the build, design decisions, problems solved and current limitations.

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
- Bash, cron and logrotate
- K3s, etcd and Traefik
- Docker, GitHub Actions and Argo CD
- Prometheus, Alertmanager and Grafana

## Project Structure

| Path | Description |
|---|---|
| `Vagrantfile` | VM provisioning |
| `app/flask/` | Flask application source |
| `scripts/` | Health check, backup and storage monitoring scripts |
| `deploy/` | Cron schedules and logrotate rules |
| `docs/network/` | Network architecture, DNS, Nginx and CA documentation |
| `docs/ldap/` | LDAP server and client configuration |
| `docs/nfs/` | NFS server and client configuration |
| `docs/application/` | Application deployment |
| `docs/kubernetes/` | K3s cluster, GitOps and monitoring |
| `docs/operations.md` | Scheduled health checks, backups and logging |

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

The `Vagrantfile` creates all seven VMs. K3s is installed separately, as described in [K3s Cluster](docs/kubernetes/k3s.md#installation).

See the `docs/` directory for service configurations. Start with [Network Architecture](docs/network/architecture.md) for the network layout and traffic flows, then [K3s Cluster](docs/kubernetes/k3s.md) for the Kubernetes platform.
