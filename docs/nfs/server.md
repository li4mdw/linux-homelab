# NFS Server

## Overview

NFSv4 runs on `storage01` and provides shared network storage for application workloads.

Storage is hosted separately from application compute, allowing multiple servers to access shared data over the network.

## Configuration

| Setting | Value |
|---|---|
| Server | `storage01` |
| IP address | `192.168.56.13` |
| Protocol | NFSv4 |
| Port | TCP 2049 |
| Export | `/srv/nfs/dev-data` |
| Authorised client | `server01` (`192.168.56.12`) |

## Export Configuration

```text
/srv/nfs/dev-data 192.168.56.12(rw,sync,root_squash,no_subtree_check)
```

The export permits read and write access from `server01`. `root_squash` maps remote root access to an unprivileged identity.

The export directory uses `nobody:nobody` ownership with `0770` permissions.

## Security

- Only `server01` is authorised to mount the export.
- The firewall permits TCP 2049 from `server01`.
- Remote root access is restricted through `root_squash`.

## Service Management

```bash
sudo systemctl status nfs-server
sudo exportfs -v
```

## Verification

Check active exports:

```bash
sudo exportfs -v
```