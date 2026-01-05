#!/bin/bash
# OpenZiti Zero Trust Demo - Cleanup Script
# Removes all containers, volumes and generated files
set -euo pipefail

# Logging
log_info() { echo "[INFO] $*"; }
log_step() { echo ""; echo "==> $*"; }

main() {
    log_step "Cleaning up OpenZiti demo environment"
    
    log_info "Stopping and removing containers"
    docker compose down -v 2>/dev/null || true
    
    log_info "Removing generated JWT files"
    rm -f ./*.jwt 2>/dev/null || true
    
    log_info "Removing generated JSON files"
    rm -f ./client.json 2>/dev/null || true
    
    log_step "Cleanup completed"
}

main "$@"
