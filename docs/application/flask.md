# Flask Application

A simple Python web application hosted on `server01` for practising application deployment and Linux service management.

## Deployment

| Setting | Value |
|---|---|
| Host | `server01` (`192.168.56.12`) |
| Application | Flask |
| Application path | `/opt/homelab-app` |
| Service account | `flaskapp` |
| Virtual environment | `/opt/homelab-app/venv` |
| Port | TCP `5000` |
| systemd service | `homelab-app` |

## Endpoints

| Endpoint | Description |
|---|---|
| `/` | Application status |
| `/health` | Health check |
| `/info` | Hostname, timestamp and NFS mount status |

## Service Management

```bash
sudo systemctl status homelab-app
sudo systemctl restart homelab-app
sudo systemctl stop homelab-app
sudo journalctl -u homelab-app
```

The service starts automatically at boot and runs as `flaskapp`.

## NFS Integration

| Setting | Value |
|---|---|
| NFS server | `storage01` (`192.168.56.13`) |
| Export | `/srv/nfs/dev-data` |
| Mount point | `/mnt/dev-data` |
| Access | `flaskapp` via supplementary `nobody` group |

The NFS share is mounted persistently through `/etc/fstab`. The application account has read/write access to the share.

**Status:** Flask application running as a systemd service with verified NFS read/write access.