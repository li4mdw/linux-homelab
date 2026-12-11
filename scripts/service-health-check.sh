#!/usr/bin/env bash

echo "Homelab Service Health Check - $(date)"
echo

failed=0

check_service() {
    local service=$1

    if systemctl is-active --quiet "$service"; then
        printf "%-20s OK\n" "$service"
    else
        printf "%-20s FAILED\n" "$service"
        logger -p user.err -t homelab-health "Service failed: $service"
        failed=1
    fi
}

services=(
    "homelab-app"
    "sssd"
    "nfs-client.target"
)

for service in "${services[@]}"; do
    check_service "$service"
done

echo

if [[ $failed -eq 0 ]]; then
    echo "Result: All checks passed."
else
    echo "Result: One or more checks failed."
fi

exit "$failed"