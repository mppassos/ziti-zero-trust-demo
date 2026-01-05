#!/bin/bash
# OpenZiti Zero Trust Demo - Traditional Access Test
# Demonstrates network exposure risks without Zero Trust
set -euo pipefail

# Configuration
readonly WEB_HOST="172.20.0.30"
readonly DB_HOST="172.20.0.20"
readonly DB_PORT="5432"
readonly WEB_PORT="80"

# Logging
log_info() { echo "[INFO] $*"; }
log_step() { echo ""; echo "==> $*"; }

# Main demonstration
main() {
    log_step "Traditional Access Demo (Without Zero Trust)"
    
    log_info "Installing network tools in client container"
    docker exec cliente-ziti apk add --quiet nmap curl 2>/dev/null || true
    
    log_step "Port scanning database server"
    docker exec cliente-ziti nmap -p "$DB_PORT" "$DB_HOST" 2>/dev/null || \
        log_info "Scan completed"
    
    log_step "Port scanning web server"
    docker exec cliente-ziti nmap -p "$WEB_PORT" "$WEB_HOST" 2>/dev/null || \
        log_info "Scan completed"
    
    log_step "Testing direct HTTP access"
    docker exec cliente-ziti curl -s "http://${WEB_HOST}" | head -5 || \
        log_info "Request completed"
    
    log_step "Analysis"
    echo "Traditional network model exposes services directly."
    echo "Any host on the network can discover and access these services."
    echo "Risk: Unauthorized access, lateral movement, data exfiltration."
}

main "$@"
