# NFS Client

**Client:** server01 (`192.168.56.12`)  
**NFS Server:** storage01 (`192.168.56.13`)

## Mount configuration

| Setting | Value |
|---|---|
| Remote export | `192.168.56.13:/srv/nfs/dev-data` |
| Local mount | `/mnt/dev-data` |
| Filesystem | NFS |
| Persistence | Configured in `/etc/fstab` |

## Verification

```bash
findmnt /mnt/dev-data
df -hT
```

**Status:** Shared storage available at `/mnt/dev-data` on server01.