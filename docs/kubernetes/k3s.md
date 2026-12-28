# K3s Cluster

## Overview

Three AlmaLinux 9 VMs run a K3s cluster for practising Kubernetes, GitOps and monitoring.

Every node is a K3s server with an embedded etcd member, and every node also runs workloads. The application manifests live in a separate repository, [`argo-practice`](https://github.com/li4mdw/argo-practice), which Argo CD deploys from.

## Configuration

| Setting | Value |
|---|---|
| K3s version | `v1.37.4+k3s1` |
| Datastore | Embedded etcd on all three nodes |
| Pod network | `10.42.0.0/16` |
| Service network | `10.43.0.0/16` |
| Network interface | `eth1` (host-only) |
| Ingress controller | Traefik (bundled with K3s) |
| Storage class | `local-path` (node disk) |

| Node | Host-only IP | Role |
|---|---|---|
| `k3s01` | `192.168.56.14` | First server, initialised the etcd cluster |
| `k3s02` | `192.168.56.15` | Joined server |
| `k3s03` | `192.168.56.16` | Joined server |

## Why Three Nodes

etcd accepts changes only while a majority of its members are available.

| Servers | Majority | Failures tolerated |
|---:|---:|---:|
| 1 | 1 | 0 |
| 2 | 2 | 0 |
| 3 | 2 | 1 |

Three is the smallest cluster that survives losing a node. All three VMs share one physical host, so this covers a node failure, not a host failure.

Three servers protect the cluster itself. An application also needs several replicas spread across nodes.

## Firewall

`firewalld` runs on every node. These rules apply to all three:

| Port or source | Purpose |
|---|---|
| `6443/tcp` | Kubernetes API |
| `2379-2380/tcp` | etcd client and peer traffic |
| `10250/tcp` | Kubelet |
| `8472/udp` | Flannel VXLAN |
| `10.42.0.0/16` (trusted zone) | Pod network |
| `10.43.0.0/16` (trusted zone) | Service network |

```bash
sudo firewall-cmd --permanent --add-port=6443/tcp
sudo firewall-cmd --permanent --add-port=2379-2380/tcp
sudo firewall-cmd --permanent --add-port=10250/tcp
sudo firewall-cmd --permanent --add-port=8472/udp
sudo firewall-cmd --permanent --zone=trusted --add-source=10.42.0.0/16
sudo firewall-cmd --permanent --zone=trusted --add-source=10.43.0.0/16
sudo firewall-cmd --reload
```

## Installation

Each VM has a NAT adapter (`eth0`) and a host-only adapter (`eth1`). `--node-ip` and `--flannel-iface` pin cluster traffic to the host-only network.

Initialise the cluster on `k3s01`:

```bash
curl -sfL https://get.k3s.io | sudo INSTALL_K3S_VERSION=v1.37.4+k3s1 \
  INSTALL_K3S_EXEC="server --cluster-init --node-ip=192.168.56.14 --flannel-iface=eth1" sh -
```

`k3s01` began as a single node using SQLite. Running the installer again with `--cluster-init` moved its data to etcd, and the existing workloads stayed up.

Join `k3s02`, then repeat on `k3s03` with its own IP once `k3s02` is `Ready`:

```bash
curl -sfL https://get.k3s.io | sudo INSTALL_K3S_VERSION=v1.37.4+k3s1 \
  K3S_TOKEN="<node-token>" \
  INSTALL_K3S_EXEC="server --server https://192.168.56.14:6443 --node-ip=192.168.56.15 --flannel-iface=eth1" sh -
```

The join token is stored on `k3s01` in `/var/lib/rancher/k3s/server/node-token`. It grants access to the cluster and is not kept in Git.

## GitOps

Argo CD watches the `app/` directory on the `main` branch of `argo-practice`. Automated sync, pruning and self-healing are enabled, so Git defines what runs and manual changes are reverted.

```text
Pull request
     |
     | GitHub Actions: build image, test every endpoint
     v
Merge to main
     |
     | Build and test again, push image to GHCR
     | Update image tag and digest in app/flask.yaml
     v
Argo CD
     |
     | Rolling update, gated by the readiness probe
     v
K3s cluster
```

- Images are pinned by commit tag and digest.
- The Flask Deployment runs three replicas with `maxSurge: 1` and `maxUnavailable: 0`.
- A release is rolled back by reverting its commit.

## Monitoring

Argo CD installs `kube-prometheus-stack` from [`app/monitoring.yaml`](https://github.com/li4mdw/argo-practice/blob/main/app/monitoring.yaml).

| Component | Purpose |
|---|---|
| Prometheus | Collects metrics and evaluates alert rules |
| Alertmanager | Groups and routes alerts |
| Grafana | Dashboards |

| Alert | Condition |
|---|---|
| `FlaskDown` | No Flask replicas are available for 1 minute |
| `FlaskErrors` | Traefik records 5xx responses from the Flask Service for 1 minute |

`FlaskErrors` uses Traefik metrics because Pod health alone misses faults in the Service. A wrong `targetPort` leaves every Pod healthy while users receive errors.

Prometheus and Grafana are reached through an SSH tunnel to the Vagrant host:

```bash
ssh -L 18080:192.168.56.14:80 <user>@<vagrant-host>
```

Then open `http://prometheus.localhost:18080` or `http://grafana.localhost:18080`.

## Failure Testing

| Test | Result |
|---|---|
| Two of three nodes powered off | `kubectl` stopped working because etcd lost its majority. The application on the remaining node kept serving |
| Broken image, one replica, no readiness probe | Outage until the change was reverted in Git |
| Same broken image, three replicas and a readiness probe | The new Pod failed, the rollout stopped and the existing Pods kept serving |
| Bug in `/info`, pipeline testing only `/health` | The bug was released. The pipeline now tests every endpoint |
| Deployment scaled by hand | Argo CD restored the replica count from Git |

## Problems and Fixes

| Problem | Cause | Fix |
|---|---|---|
| `vagrant up` timed out waiting for SSH on a new node | `node.ssh.host` pointed at the host-only IP before that address existed | Leave the `node.ssh` settings out for K3s nodes, so Vagrant uses its forwarded port |
| `sudo: k3s: command not found` | The `sudo` search path leaves out `/usr/local/bin` | `sudo ln -s /usr/local/bin/k3s /usr/bin/k3s` |
| `vagrant up` stopped at `infra01` | The `/vagrant` shared folder failed to mount after a kernel update | Disable the unused shared folder in the `Vagrantfile` |
| Mounts failed on `server01` after a restart | `server01` started before `storage01` | Start `storage01` first |

## Current Limitations

- The `Vagrantfile` in this repository does not include the K3s nodes or the `Vagrantfile` fixes above yet. Node memory and disk placement are still being settled.
- `k3s03` stopped responding on 27 December 2026, shortly after monitoring was added. The cause is not confirmed. Memory pressure and slow disk are the main suspects: `k3s02` and `k3s03` have 3 GB of memory each and their disks are on a hard drive.
- Prometheus reported `TargetDown` after installation. The likely cause is `node-exporter` on `9100/tcp`, which is not in the firewall rules above.
- The PostgreSQL database and its backup to `storage01` are defined in `argo-practice` but not running yet. The NFS exports still allow only `server01`.
- The cluster serves HTTP on the host-only network. It is not published through `gateway01`.

## Verification

Check the nodes and workloads:

```bash
sudo k3s kubectl get nodes -o wide
sudo k3s kubectl get pods -A
```

Check Argo CD sync status:

```bash
sudo k3s kubectl get application -n argocd
```

Check the application through Traefik:

```bash
curl -H "Host: flask.lab.test" http://192.168.56.14/info
```

## Related Documentation

- [Network Architecture](../network/architecture.md)
- [Flask Application](../application/flask.md)
- [NFS Server](../nfs/server.md)
- [`argo-practice` repository](https://github.com/li4mdw/argo-practice)
