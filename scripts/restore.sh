#!/bin/bash
# Oasis Restore Script
# Restores PostgreSQL database and MinIO storage from backup

set -e

if [ -z "$1" ]; then
    echo "Usage: ./restore.sh <backup_name>"
    echo ""
    echo "Available backups:"
    ls -1 backups/ | grep "oasis_backup_"
    exit 1
fi

BACKUP_NAME="$1"
BACKUP_DIR="${BACKUP_DIR:-./backups}"

echo "=== Oasis Restore Script ==="
echo "Restoring from: $BACKUP_NAME"
echo ""

# Confirmation prompt
read -p "⚠️  This will overwrite existing data. Continue? (yes/no): " confirm
if [ "$confirm" != "yes" ]; then
    echo "Restore cancelled"
    exit 0
fi

# Step 1: Restore PostgreSQL
echo ""
echo "📦 Step 1/2: Restoring PostgreSQL database..."

# Check if backup file exists
if [ -f "$BACKUP_DIR/${BACKUP_NAME}.sql.gz" ]; then
    # Decompress and restore
    gunzip -c "$BACKUP_DIR/${BACKUP_NAME}.sql.gz" | docker exec -i oasis_postgres psql -U postgres
    echo "✅ Database restored successfully"
elif [ -f "$BACKUP_DIR/${BACKUP_NAME}.sql" ]; then
    # Restore uncompressed backup
    cat "$BACKUP_DIR/${BACKUP_NAME}.sql" | docker exec -i oasis_postgres psql -U postgres
    echo "✅ Database restored successfully"
else
    echo "❌ Error: Database backup not found!"
    exit 1
fi

# Step 2: Restore MinIO storage
echo ""
echo "📦 Step 2/2: Restoring MinIO storage..."

if [ -f "$BACKUP_DIR/${BACKUP_NAME}_minio.tar.gz" ]; then
    # Extract backup
    tar -xzf "$BACKUP_DIR/${BACKUP_NAME}_minio.tar.gz" -C "$BACKUP_DIR"

    # Restore using MinIO client
    if command -v mc &> /dev/null; then
        # Configure mc alias
        mc alias set local http://localhost:9000 ${MINIO_ACCESS_KEY} ${MINIO_SECRET_KEY}

        # Mirror backup to MinIO
        mc mirror "$BACKUP_DIR/${BACKUP_NAME}_minio/oasis-storage" local/oasis-storage

        # Cleanup
        rm -rf "$BACKUP_DIR/${BACKUP_NAME}_minio"

        echo "✅ MinIO storage restored successfully"
    else
        echo "⚠️  Warning: MinIO client (mc) not found. Cannot restore storage."
        echo "   Install with: brew install minio/stable/mc (macOS) or apt-get install mc (Ubuntu)"
    fi
else
    echo "⚠️  Warning: MinIO backup not found. Skipping storage restore."
fi

echo ""
echo "✅ Restore complete!"
echo ""
echo "🔄 Restart services to apply changes:"
echo "   docker-compose restart"
