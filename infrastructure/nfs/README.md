# NFS Server

**Host:** storage01 (`192.168.56.13`)

## Configuration

| Setting | Value |
|---|---|
| NFS export | `/srv/nfs/dev-data` |
| Authorised client | `192.168.56.12` |
| NFS service | `nfs-server` |
| Firewall | NFS access permitted |

## Management

```bash
sudo exportfs -v
sudo systemctl status nfs-server
```

**Status:** NFS share available to server01.