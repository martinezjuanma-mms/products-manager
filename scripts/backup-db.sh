#!/bin/bash

BACKUP_DIR="./backups"
TIMESTAMP=$(date +"%Y%m%d_%H%M%S")

echo "💾 Starting database backup..."

# Create backups directory if it doesn't exist
mkdir -p $BACKUP_DIR

# Function for local backup (Docker)
backup_local() {
    echo "🐳 Backing up local PostgreSQL database..."
    docker-compose exec -T db pg_dump -U postgres products_manager > \
        "$BACKUP_DIR/local_backup_$TIMESTAMP.sql"
    
    if [ $? -eq 0 ]; then
        echo "✅ Local backup completed: $BACKUP_DIR/local_backup_$TIMESTAMP.sql"
    else
        echo "❌ Local backup failed"
        exit 1
    fi
}

# Function for GCP Cloud SQL backup
backup_gcp() {
    echo "☁️  Creating GCP Cloud SQL backup..."
    gcloud sql backups create \
        --instance=products-manager-db \
        --description="Manual backup $TIMESTAMP"
    
    if [ $? -eq 0 ]; then
        echo "✅ GCP Cloud SQL backup created"
    else
        echo "❌ GCP Cloud SQL backup failed"
        exit 1
    fi
}

# Detect environment and perform appropriate backup
if kubectl get pods &> /dev/null; then
    # In Kubernetes, use GCP
    if gcloud auth list --filter="status:ACTIVE" --format="value(account)" | head -1 &> /dev/null; then
        backup_gcp
    else
        echo "❌ Could not determine cloud provider"
        exit 1
    fi
elif docker-compose ps &> /dev/null; then
    backup_local
else
    echo "❌ No valid environment detected"
    exit 1
fi

echo "🎉 Database backup complete!"