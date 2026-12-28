# DNS

## Overview

Internal DNS runs on `infra01` and provides hostname resolution for the `homelab.test` domain.

VMs and services can be accessed using hostnames rather than IP addresses.

## Configuration

| Setting | Value |
|---|---|
| DNS server | `infra01` |
| IP address | `192.168.56.11` |
| Domain | `homelab.test` |

## Host Records

| Hostname | IP Address |
|---|---|
| `infra01.homelab.test` | `192.168.56.11` |
| `server01.homelab.test` | `192.168.56.12` |
| `storage01.homelab.test` | `192.168.56.13` |
| `app.homelab.test` | `192.168.0.128` |

`gateway01` and the K3s nodes have no DNS records and are reached by IP address.

## Verification

```bash
nslookup server01.homelab.test 192.168.56.11
```