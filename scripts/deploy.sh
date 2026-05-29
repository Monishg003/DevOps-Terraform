#!/bin/bash
set -euo pipefail
# ================================================
# Deploy infrastructure for an environment
# Usage: ./scripts/deploy.sh staging
#        ./scripts/deploy.sh production
# ================================================

ENVIRONMENT="${1:-}"

if [ -z "$ENVIRONMENT" ]; then
    echo "Usage: $0 <staging|production>"
    exit 1
fi

ENV_DIR="environments/$ENVIRONMENT"

if [ ! -d "$ENV_DIR" ]; then
    echo "❌ Environment directory not found: $ENV_DIR"
    exit 1
fi

log() { echo "[$(date '+%H:%M:%S')] $1"; }

log "================================================"
log " Deploying: $ENVIRONMENT"
log "================================================"

cd "$ENV_DIR"

log "Step 1: Initializing Terraform..."
terraform init -upgrade

log "Step 2: Validating configuration..."
terraform validate

log "Step 3: Planning infrastructure..."
terraform plan -out=tfplan

log "Step 4: Applying infrastructure..."
terraform apply tfplan

log "Step 5: Showing outputs..."
terraform output

log "================================================"
log " ✅ $ENVIRONMENT deployment complete!"
log "================================================"
