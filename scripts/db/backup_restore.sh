#!/bin/bash
# Database Backup and Restore Script for Supabase/PostgreSQL

set -e

BACKUP_DIR="${BACKUP_DIR:-./backups}"
TIMESTAMP=$(date +%Y%m%d_%H%M%S)

# Database connection (use environment variables)
DB_HOST="${SUPABASE_DB_HOST:-localhost}"
DB_PORT="${SUPABASE_DB_PORT:-54322}"
DB_NAME="${SUPABASE_DB_NAME:-postgres}"
DB_USER="${SUPABASE_DB_USER:-postgres}"

echo "=== Oasis Database Backup & Restore Utility ==="

function backup() {
    echo "Creating backup directory: $BACKUP_DIR"
    mkdir -p "$BACKUP_DIR"

    BACKUP_FILE="$BACKUP_DIR/oasis_backup_$TIMESTAMP.sql"
    
    echo "Backing up database to: $BACKUP_FILE"
    pg_dump -h "$DB_HOST" -p "$DB_PORT" -U "$DB_USER" -d "$DB_NAME" \
        --clean --if-exists --no-owner --no-acl \
        -f "$BACKUP_FILE"

    echo "Compressing backup..."
    gzip "$BACKUP_FILE"

    echo "✅ Backup completed: ${BACKUP_FILE}.gz"
    ls -lh "${BACKUP_FILE}.gz"
}

function restore() {
    if [ -z "$1" ]; then
        echo "❌ Error: Please specify backup file to restore"
        echo "Usage: $0 restore <backup-file.sql.gz>"
        exit 1
    fi

    RESTORE_FILE="$1"
    
    if [ ! -f "$RESTORE_FILE" ]; then
        echo "❌ Error: Backup file not found: $RESTORE_FILE"
        exit 1
    fi

    echo "⚠️  WARNING: This will OVERWRITE the current database!"
    read -p "Are you sure? (yes/no): " confirm
    
    if [ "$confirm" != "yes" ]; then
        echo "Restore cancelled."
        exit 0
    fi

    echo "Decompressing backup..."
    gunzip -c "$RESTORE_FILE" > /tmp/restore_temp.sql

    echo "Restoring database from: $RESTORE_FILE"
    psql -h "$DB_HOST" -p "$DB_PORT" -U "$DB_USER" -d "$DB_NAME" \
        -f /tmp/restore_temp.sql

    rm /tmp/restore_temp.sql

    echo "✅ Restore completed successfully"
}

function list_backups() {
    echo "Available backups in $BACKUP_DIR:"
    ls -lh "$BACKUP_DIR"/*.sql.gz 2>/dev/null || echo "No backups found"
}

case "$1" in
    backup)
        backup
        ;;
    restore)
        restore "$2"
        ;;
    list)
        list_backups
        ;;
    *)
        echo "Usage: $0 {backup|restore|list} [file]"
        echo ""
        echo "Commands:"
        echo "  backup          - Create a new database backup"
        echo "  restore <file>  - Restore from a backup file"
        echo "  list            - List available backups"
        exit 1
        ;;
esac
