# NFS Server

## Server Configuration

| Setting | Value |
|---|---|
| Host | `storage01` |
| Address | `192.168.56.13` |
| Service | NFS (`nfs-server`) |
| Export path | `/srv/nfs/dev-data` |
| Protocol | NFSv4 |
| Port | TCP `2049` |

## Export Configuration

The export is authorised for `server01` only.

```text
/srv/nfs/dev-data 192.168.56.12(rw,sync,root_squash,no_subtree_check)
```

- Directory owner: `nobody:nobody`
- Directory permissions: `0770`
- NFS service enabled at boot.
- Firewall allows TCP `2049` from `192.168.56.12`.

## Management

```bash
sudo exportfs -v
sudo systemctl status nfs-server
```

