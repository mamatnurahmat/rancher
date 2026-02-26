#!/bin/bash

# Configuration
CONTAINER_NAME="rancher"
BACKUP_DIR="./backups"

# Check if backup file is provided
if [ -z "$1" ]; then
    echo "Usage: $0 <backup-file-path>"
    echo "Example: $0 ./backups/rancher-data-backup-2026-02-26_22-51-34.tar.gz"
    exit 1
fi

BACKUP_PATH="$1"

if [ ! -f "$BACKUP_PATH" ]; then
    echo "Error: Backup file not found at $BACKUP_PATH"
    exit 1
fi

echo "--- Starting Rancher Restore ---"
echo "WARNING: This will overwrite existing data in the '$CONTAINER_NAME' container."
read -p "Are you sure you want to proceed? (y/N) " confirm
if [[ ! $confirm =~ ^[Yy]$ ]]; then
    echo "Restore cancelled."
    exit 0
fi

# 1. Stop Rancher container
echo "1. Stopping Rancher container..."
docker stop "$CONTAINER_NAME"

# 2. Extract backup into the container's volume
echo "2. Restoring data from $BACKUP_PATH..."
# We use --volumes-from to access the exact same path. 
# The -C / part in tar tells it to extract relative to root (since backup includes absolute path /var/lib/rancher)
docker run --rm --volumes-from "$CONTAINER_NAME" \
  -v "$(readlink -f "$BACKUP_PATH"):/backup.tar.gz" \
  busybox sh -c "rm -rf /var/lib/rancher/* && tar zxvf /backup.tar.gz -C /"

# 3. Start Rancher container
echo "3. Restarting Rancher container..."
docker start "$CONTAINER_NAME"

echo "--- Restore Completed ---"
