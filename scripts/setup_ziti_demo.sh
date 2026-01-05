#!/bin/bash
# OpenZiti Zero Trust Demo - Setup Script
# Configures services, policies and client identity for demonstration
set -euo pipefail

# Configuration
readonly CLI="/var/openziti/ziti-bin/ziti"
readonly CTRL="localhost:1280"
readonly CONTAINER="ziti-controller"
readonly ADMIN_USER="admin"
readonly ADMIN_PASS="admin"

# Logging functions
log_info()  { echo "[INFO]  $*"; }
log_error() { echo "[ERROR] $*" >&2; }
log_step()  { echo ""; echo "==> $*"; }

# Validates prerequisites
check_prerequisites() {
    if ! command -v docker &> /dev/null; then
        log_error "Docker is not installed"
        exit 1
    fi
    
    if ! docker compose ps --quiet 2>/dev/null | grep -q .; then
        log_error "Docker Compose services are not running. Run: docker compose up -d"
        exit 1
    fi
}

# Executes Ziti CLI command in container
ziti_exec() {
    docker compose exec "$CONTAINER" "$CLI" "$@"
}

# Authenticates with controller
authenticate() {
    log_step "Authenticating with controller"
    ziti_exec edge login "$CTRL" -u "$ADMIN_USER" -p "$ADMIN_PASS" --yes
}

# Creates web service configuration
create_web_service() {
    log_step "Creating web.service"
    
    ziti_exec edge create config web.intercept.v1 intercept.v1 \
        '{"protocols":["tcp"],"addresses":["web.service"],"portRanges":[{"low":80,"high":80}]}'
    
    ziti_exec edge create config web.host.v1 host.v1 \
        '{"protocol":"tcp","address":"app-interna","port":80}'
    
    ziti_exec edge create service web.service --configs web.intercept.v1,web.host.v1
}

# Creates database service configuration
create_db_service() {
    log_step "Creating db.service"
    
    ziti_exec edge create config db.intercept.v1 intercept.v1 \
        '{"protocols":["tcp"],"addresses":["db.service"],"portRanges":[{"low":5432,"high":5432}]}'
    
    ziti_exec edge create config db.host.v1 host.v1 \
        '{"protocol":"tcp","address":"postgres-db","port":5432}'
    
    ziti_exec edge create service db.service --configs db.intercept.v1,db.host.v1
}

# Creates service policies (Dial/Bind)
create_policies() {
    log_step "Creating service policies"
    
    # Web service policies
    ziti_exec edge create service-policy dialWeb Dial \
        --service-roles "@web.service" --identity-roles "#all"
    ziti_exec edge create service-policy bindWeb Bind \
        --service-roles "@web.service" --identity-roles "#all"
    
    # Database service policies
    ziti_exec edge create service-policy dialDB Dial \
        --service-roles "@db.service" --identity-roles "#all"
    ziti_exec edge create service-policy bindDB Bind \
        --service-roles "@db.service" --identity-roles "#all"
}

# Creates and exports client identity
create_client_identity() {
    log_step "Creating client identity"
    
    ziti_exec edge create identity device client \
        -o /persistent/client.jwt -a "clients"
    
    local container_name
    container_name=$(docker compose ps -q "$CONTAINER" | head -1)
    docker cp "${container_name}:/persistent/client.jwt" ./client.jwt
    
    log_info "Client JWT exported to ./client.jwt"
}

# Displays post-setup instructions
show_instructions() {
    log_step "Setup completed successfully"
    echo ""
    echo "Verify services:"
    echo "  docker compose exec $CONTAINER $CLI edge list services"
    echo ""
    echo "Client setup (macOS):"
    echo "  1. Install tunneler: brew install openziti/ziti/ziti-tunnel"
    echo "  2. Enroll: ziti-edge-tunnel enroll ./client.jwt"
    echo "  3. Run tunnel: ziti-edge-tunnel run -i client.json"
    echo ""
    echo "Test access:"
    echo "  curl http://web.service"
    echo "  psql -h db.service -U appuser -d appdb"
}

# Main execution
main() {
    log_step "OpenZiti Zero Trust Demo Setup"
    
    check_prerequisites
    authenticate
    create_web_service
    create_db_service
    create_policies
    create_client_identity
    show_instructions
}

main "$@"
