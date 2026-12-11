#!/usr/bin/env bash

echo "Homelab Storage Health Check - $(date)"
echo

THRESHOLD=80
failed=0

check_mount() {
    local mount=$1

    if ! mountpoint -q "$mount" || ! timeout 5 stat "$mount" >/dev/null 2>&1; then
        echo "$mount: FAILED - Mount unavailable"
        logger -p user.err -t homelab-storage "Mount unavailable: $mount"
        failed=1
        return 1
    fi

    echo "$mount: MOUNTED"
    return 0
}

check_disk_usage() {
    local filesystem=$1
    local usage

    usage=$(timeout 5 df -P "$filesystem" 2>/dev/null | awk 'NR==2 {gsub(/%/, "", $5); print $5}')

    if [[ ! "$usage" =~ ^[0-9]+$ ]]; then
        echo "$filesystem: FAILED - Unable to determine disk usage"
        logger -p user.err -t homelab-storage "Unable to determine disk usage: $filesystem"
        failed=1
    elif (( usage >= THRESHOLD )); then
        echo "$filesystem: WARNING - ${usage}% used"
        logger -p user.warning -t homelab-storage "High disk usage: $filesystem at ${usage}%"
        failed=1
    else
        echo "$filesystem: OK - ${usage}% used"
    fi
}

check_mount "/mnt/dev-data" && check_disk_usage "/mnt/dev-data"
check_mount "/mnt/backups" && check_disk_usage "/mnt/backups"

echo
check_disk_usage "/"

echo

if [[ $failed -eq 0 ]]; then
    echo "Result: All storage checks passed."
else
    echo "Result: One or more storage checks failed."
fi

exit "$failed"