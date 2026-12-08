
# Operations

Operational scripts and scheduled tasks run on `server01`.

## Service Health Monitoring

`scripts/service-health-check.sh`

- Checks `homelab-app`, `sssd` and `nfs-client.target`.
- Runs every 5 minutes as root.
- Logs output to `/var/log/homelab-health.log`.
- Writes failures to the system journal using `homelab-health`.

## Application Backups

`scripts/backup-app.sh`

- Archives `/opt/homelab-app` to `/mnt/backups`.
- Runs daily at 02:00 as the LDAP `backup` account.
- Stores `homelab-app-latest.tar.gz` and `homelab-app-previous.tar.gz`.
- Excludes `venv` and `.cache`.
- Validates the source directory and NFS mount before creating a backup.
- Rotates existing backups only after successful archive creation.
- Logs output to `/var/log/homelab-backup.log`.

## Storage Monitoring

`scripts/storage-check.sh`

- Monitors `/`, `/mnt/dev-data` and `/mnt/backups`.
- Warns when filesystem usage reaches 80%.
- Validates NFS mount availability and accessibility.
- Runs every 15 minutes as root.
- Logs output to `/var/log/homelab-storage.log`.
- Writes failures and usage warnings to the system journal using `homelab-storage`.

## Logging

- Health, backup and storage logs are rotated weekly.
- Four rotated logs are retained.
- Rotated logs are compressed.
- Health and storage logs are owned by `root:root` with mode `640`.
- Backup log is owned by `backup:backup` with mode `640`.

## Configuration

| Configuration | Active location |
|---|---|
| Cron schedules | `/etc/cron.d/` |
| Logrotate rules | `/etc/logrotate.d/` |
| Scripts | `/opt/homelab-scripts/` |

Repository configurations are maintained under `deploy/`.
