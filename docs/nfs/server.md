
# NFS Server

## Overview

`storage01` provides dedicated shared storage to the homelab using NFSv4.

The storage platform uses a separate 100 GB virtual disk with LVM to provide independent volumes for application data and backups.

`server01` is currently the authorised NFS client.

## Storage Layout

The dedicated disk `/dev/sdb` is configured using LVM.

| Component | Name | Size |
|---|---|---:|
| Volume group | `vg_storage` | 100 GB |
| Logical volume | `lv_dev` | 30 GB |
| Logical volume | `lv_backups` | 50 GB |
| Unallocated space | Available for expansion | ~20 GB |

Both logical volumes use XFS and mount persistently through `/etc/fstab`.

```text
/dev/sdb
└── vg_storage
    ├── lv_dev       30 GB  → /srv/nfs/dev-data
    └── lv_backups   50 GB  → /srv/nfs/backups
```

## NFS Exports

Two directories are exported to `server01` at `192.168.56.12`.

| Export | Purpose |
|---|---|
| `/srv/nfs/dev-data` | Flask application data |
| `/srv/nfs/backups` | Backup storage |

Export configuration:

```text
/srv/nfs/dev-data 192.168.56.12(rw,sync,root_squash,no_subtree_check)
/srv/nfs/backups 192.168.56.12(rw,sync,root_squash,no_subtree_check)
```


## Permissions

Directory ownership is configured using numeric UID/GID values.

| Directory | UID | GID | Permissions |
|---|---:|---:|---|
| `/srv/nfs/dev-data` | 994 | 992 | `2770` |
| `/srv/nfs/backups` | 2001 | 2001 | `2770` |

The application data directory uses the local `flaskapp` service account identity from `server01`.

The backup directory uses the LDAP `backup` account and group. 

## Access Control

- NFS access is restricted to `server01`.
- Both exports use `root_squash`.
- Directory permissions restrict access to the relevant service identities.
- Application data and backups use separate filesystems and permissions.


## Verification

Check mounted filesystems:

```bash
df -hT
```

Inspect active exports:

```bash
sudo exportfs -v
```

Display configured exports:

```bash
cat /etc/exports
```
