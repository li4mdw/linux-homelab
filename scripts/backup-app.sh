#!/usr/bin/env bash

set -euo pipefail
umask 077

SOURCE="/opt/homelab-app"
DESTINATION="/mnt/backups"

LATEST="$DESTINATION/homelab-app-latest.tar.gz"
PREVIOUS="$DESTINATION/homelab-app-previous.tar.gz"
TEMP="$DESTINATION/homelab-app-new.tar.gz"

create_backup() {
    if [[ ! -d "$SOURCE" ]]; then
        echo "ERROR: Source directory does not exist."
        return 1
    fi

    if ! mountpoint -q "$DESTINATION"; then
        echo "ERROR: Backup destination is not mounted."
        return 1
    fi

    echo "Creating backup..."

    if ! tar -czf "$TEMP" \
        --exclude="venv" \
        --exclude=".cache" \
        -C "$(dirname "$SOURCE")" \
        "$(basename "$SOURCE")"; then
        echo "ERROR: Backup creation failed."
        rm -f "$TEMP"
        return 1
    fi

    # Rotate existing backups.
    rm -f "$PREVIOUS"

    if [[ -f "$LATEST" ]]; then
        mv "$LATEST" "$PREVIOUS"
    fi

    mv "$TEMP" "$LATEST"

    echo "Backup successful: $LATEST"
}

echo "Homelab Application Backup"
echo

if create_backup; then
    echo
    echo "Result: Backup completed successfully."
    exit 0
else
    echo
    echo "Result: Backup failed."
    exit 1
fi