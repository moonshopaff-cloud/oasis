#!/bin/bash
# Oasis Backup Script
# Creates backups of PostgreSQL database and MinIO storage

set -e

BACKUP_DIR="${BACKUP_DIR:-./backups}"
TIMESTAMP=$(date +%Y%m%d_%H%M%S)
BACKUP_NAME="oasis_backup_${TIMESTAMP}"

echo "=== Oasis Backup Script ==="
echo "Backup directory: $BACKUP_DIR"
echo "Timestamp: $TIMESTAMP"
echo ""

# Create backup directory
mkdir -p "$BACKUP_DIR"

# Step 1: Backup PostgreSQL
echo "📦 Step 1/2: Backing up PostgreSQL database..."
docker exec oasis_postgres pg_dumpall -U postgres > "$BACKUP_DIR/${BACKUP_NAME}.sql"
echo "✅ Database backed up to: $BACKUP_DIR/${BACKUP_NAME}.sql"

# Compress database backup
gzip "$BACKUP_DIR/${BACKUP_NAME}.sql"
echo "✅ Database backup compressed: $BACKUP_DIR/${BACKUP_NAME}.sql.gz"
echo ""

# Step 2: Backup MinIO storage
echo "📦 Step 2/2: Backing up MinIO storage..."
# Create MinIO backup directory
mkdir -p "$BACKUP_DIR/${BACKUP_NAME}_minio"

# Use MinIO client to sync buckets
# Note: Requires mc (MinIO client) installed
if command -v mc &> /dev/null; then
    # Configure mc alias
    mc alias set local http://localhost:9000 ${MINIO_ACCESS_KEY} ${MINIO_SECRET_KEY}

    # Mirror all buckets
    mc mirror local/oasis-storage "$BACKUP_DIR/${BACKUP_NAME}_minio/oasis-storage"

    # Compress MinIO backup
    tar -czf "$BACKUP_DIR/${BACKUP_NAME}_minio.tar.gz" -C "$BACKUP_DIR" "${BACKUP_NAME}_minio"
    rm -rf "$BACKUP_DIR/${BACKUP_NAME}_minio"

    echo "✅ MinIO storage backed up to: $BACKUP_DIR/${BACKUP_NAME}_minio.tar.gz"
else
    echo "⚠️  Warning: MinIO client (mc) not found. Skipping storage backup."
    echo "   Install with: brew install minio/stable/mc (macOS) or apt-get install mc (Ubuntu)"
fi

echo ""
echo "✅ Backup complete!"
echo ""
echo "📦 Backup files:"
ls -lh "$BACKUP_DIR/${BACKUP_NAME}"*
echo ""
echo "💾 Total backup size:"
du -sh "$BACKUP_DIR"

# Cleanup old backups (keep last 7 days)
echo ""
echo "🧹 Cleaning up old backups (keeping last 7 days)..."
find "$BACKUP_DIR" -name "oasis_backup_*" -type f -mtime +7 -delete
echo "✅ Cleanup complete"
