# NFS Client

## Client Configuration

| Setting | Value |
|---|---|
| Host | `server01` |
| Address | `192.168.56.12` |
| NFS server | `storage01` (`192.168.56.13`) |
| Remote export | `192.168.56.13:/srv/nfs/dev-data` |
| Local mount | `/mnt/dev-data` |
| Filesystem | NFSv4 |

## Mount Configuration

Persistent mounting is configured through `/etc/fstab`.

```text
192.168.56.13:/srv/nfs/dev-data /mnt/dev-data nfs4 rw,hard,_netdev 0 0
```

## Verification

```bash
findmnt /mnt/dev-data
df -hT /mnt/dev-data
```

