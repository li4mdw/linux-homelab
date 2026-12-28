# K3s Cluster

## Overview

A three-node, highly available K3s cluster running a containerised Flask application. Releases go through Git, monitoring watches what users see, and each part was broken on purpose to check how it fails.

The application code, pipeline and manifests are in [`argo-practice`](https://github.com/li4mdw/argo-practice).

## Platform

| Area | Implementation |
|---|---|
| Nodes | `k3s01`, `k3s02` and `k3s03`, each with 2 CPUs and 4 GB memory |
| Control plane | K3s `v1.37.4+k3s1` with embedded etcd on every node |
| Networking | Flannel over the host-only network, Traefik ingress |
| Firewall | `firewalld` on every node, with the K3s ports opened and the pod and service networks trusted |
| Delivery | GitHub Actions, GHCR and Argo CD |
| Monitoring | Prometheus, Alertmanager and Grafana |

## Release Flow

```text
Pull request
     |
     | Build image, test every endpoint
     v
Merge to main
     |
     | Push image, update its digest in Git
     v
Argo CD
     |
     | Rolling update, gated by a readiness probe
     v
K3s cluster
```

Argo CD reverts manual changes to match Git. A release is rolled back by reverting its commit.

## What I Tested

| Failure | Outcome |
|---|---|
| Two of three nodes powered off | `kubectl` stopped working, but the application kept serving from the remaining node |
| Broken image, single replica | Outage until the change was reverted in Git |
| Same image, three replicas and a readiness probe | The rollout stopped and users saw no outage |
| Bug in an endpoint the pipeline didn't test | It was released, so the pipeline now tests every endpoint |
| Replicas changed by hand | Argo CD restored the count from Git |

## What I Learned

- **A passing build is not a working application.** Tests catch bugs before release. Readiness probes stop the ones that prevent it from starting.
- **Healthy Pods don't mean happy users.** A wrong Service port leaves every Pod running, so one alert watches Traefik for errors as well as one for Pod availability.
- **etcd needs fast disks.** Two nodes on a hard drive slowed the cluster, and one stopped responding once monitoring was added. Both now run on an SSD with more memory.
- **Cluster traffic needs the right interface.** Vagrant gives each VM a NAT adapter first, so K3s is pinned to the host-only one.

## Next

- PostgreSQL backups to `storage01`, with a timed restore
- Encrypted secrets in Git
- HTTPS access through `gateway01`
