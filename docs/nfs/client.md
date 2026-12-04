# NFS Client Configuration

## Overview

`server01` mounts shared storage from `storage01` using NFSv4.

The mounted directory provides persistent shared storage for the Flask application.

## Configuration

| Setting | Value |
|---|---|
| Client | `server01` |
| NFS server | `storage01` (`192.168.56.13`) |
| Export | `/srv/nfs/dev-data` |
| Mount point | `/mnt/dev-data` |
| Protocol | NFSv4 |
| Port | TCP 2049 |

## Persistent Mount

The following entry in `/etc/fstab` mounts the export automatically:

```text
192.168.56.13:/srv/nfs/dev-data /mnt/dev-data nfs4 rw,hard,_netdev 0 0
```

`_netdev` ensures the mount is treated as a network filesystem. `hard` retries NFS requests if the server becomes unavailable.

## Verification

Check the mount:

```bash
findmnt /mnt/dev-data
```

Check available storage:

```bash
df -h /mnt/dev-data
```

Test write access:

```bash
touch /mnt/dev-data/test-file
```