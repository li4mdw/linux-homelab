# Flask Application

## Overview

A Flask application runs on `server01` to practise application deployment and Linux service management.

Nginx provides HTTPS access and forwards requests to the local Flask service. The application also checks the NFS mount on `storage01`.

## Configuration

| Setting | Value |
|---|---|
| Server | `server01` |
| Application directory | `/opt/homelab-app` |
| Service account | `flaskapp` |
| Python environment | `/opt/homelab-app/venv` |
| Systemd service | `homelab-app` |
| Application port | `5000` |
| NFS mount | `/mnt/dev-data` |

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
sudo systemctl enable homelab-app
```

View application logs:

```bash
sudo journalctl -u homelab-app -f
```

## NFS Integration

The application accesses shared storage through `/mnt/dev-data`.

The `flaskapp` service account has the required permissions to write to the mounted directory.

## Verification

Check application health locally:

```bash
curl http://127.0.0.1:5000/health
```

Check application information:

```bash
curl http://127.0.0.1:5000/info
```