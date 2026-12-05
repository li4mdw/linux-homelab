
# NFS Client

## Overview

`server01` automatically mounts two NFSv4 exports from `storage01` at `192.168.56.13` at boot.

| Remote export | Local mount point | Purpose |
|---|---|---|
| `/srv/nfs/dev-data` | `/mnt/dev-data` | Flask application data |
| `/srv/nfs/backups` | `/mnt/backups` | Backup storage |


## Mount Configuration

```fstab
192.168.56.13:/srv/nfs/dev-data /mnt/dev-data nfs4 rw,hard,_netdev 0 0
192.168.56.13:/srv/nfs/backups /mnt/backups nfs4 rw,hard,_netdev 0 0
```

## Application Data

The Flask application accesses shared data through:

```text
/mnt/dev-data
```

## Backup Storage

Backup files are stored under:

```text
/mnt/backups
```

The `backup` service account is managed centrally through OpenLDAP.

| Attribute | Value |
|---|---|
| Username | `backup` |
| UID | `2001` |
| Primary group | `backup` |
| GID | `2001` |
| Login shell | `/sbin/nologin` |


## Verification

Check active mounts:

```bash
findmnt /mnt/dev-data
findmnt /mnt/backups
```

Check available capacity:

```bash
df -hT /mnt/dev-data /mnt/backups
```

Check the backup identity:

```bash
id backup
```

Test backup directory access:

```bash
sudo -u backup touch /mnt/backups/test.txt
sudo -u backup ls -l /mnt/backups/
sudo -u backup rm /mnt/backups/test.txt
```
