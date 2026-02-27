#!/bin/bash

# Configuration
CONTAINER_NAME="rancher"
BACKUP_DIR="./backups"
TIMESTAMP=$(date +%Y-%m-%d_%H-%M-%S)
BACKUP_FILE="rancher-data-backup-${TIMESTAMP}.tar.gz"

# Ensure backup directory exists
mkdir -p "$BACKUP_DIR"

echo "--- Starting Rancher Backup ---"

# 1. Stop the Rancher container
echo "1. Stopping Rancher container..."
docker stop "$CONTAINER_NAME"

# 2. Create backup from the container's volume
echo "2. Creating tarball of /var/lib/rancher..."
docker run --rm --volumes-from "$CONTAINER_NAME" \
  -v "$(pwd)/$BACKUP_DIR:/backup" \
  busybox tar zcvf "/backup/$BACKUP_FILE" /var/lib/rancher

# 3. Start the Rancher container back up
echo "3. Restarting Rancher container..."
docker start "$CONTAINER_NAME"

echo "--- Backup Completed ---"
echo "Location: $BACKUP_DIR/$BACKUP_FILE"
echo "Note: Keep this backup file in a safe, off-site location."
