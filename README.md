# Zero Trust Network Demo with OpenZiti

A practical demonstration of Zero Trust architecture principles using OpenZiti, Docker, and automated scripts.

## Overview

This project implements a proof-of-concept demonstrating the core Zero Trust principle: **"Never trust, always verify"**. Services are made invisible to the traditional network and accessible only through identity-based authentication.

### Key Concepts Demonstrated

- **Dark Services**: Network services with no exposed ports
- **Identity-Based Access**: Authentication via cryptographic identities instead of network location
- **Instant Revocation**: Access can be revoked immediately by deleting identities
- **Micro-segmentation**: Fine-grained service-level access policies

## Architecture

```
+------------------+     +-------------------+     +------------------+
|   Client with    |     |   OpenZiti        |     |   Backend        |
|   Ziti Identity  | --> |   Overlay Network | --> |   Services       |
|   (JWT/JSON)     |     |   (Encrypted)     |     |   (No open ports)|
+------------------+     +-------------------+     +------------------+
```

### Components

| Component | Description | Port |
|-----------|-------------|------|
| ziti-controller | Central management plane | 1280, 6262 |
| ziti-edge-router | Data plane for traffic routing | 3022, 10080 |
| ziti-console (ZAC) | Web administration interface | 8443 |
| app-interna | Demo web service (nginx) | 8080* |
| postgres-db | Demo database service | 5432* |

*Ports exposed only for baseline demonstration of traditional access.

## Prerequisites

- Docker and Docker Compose
- macOS, Linux, or Windows with WSL2
- 4GB RAM minimum

## Quick Start

### 1. Start the Environment

```bash
docker compose up -d
```

Wait for all services to become healthy (approximately 60 seconds):

```bash
docker compose ps
```

### 2. Configure Zero Trust Services

```bash
./scripts/setup_ziti_demo.sh
```

This script will:
- Authenticate with the controller
- Create web.service and db.service configurations
- Set up Dial/Bind policies
- Generate client identity (client.jwt)

### 3. Access the Admin Console

Open https://localhost:8443 in your browser and accept the self-signed certificate.

- **Username**: admin
- **Password**: admin

## Demo Scripts

### Traditional Access (Baseline)

Demonstrates the risks of traditional network exposure:

```bash
./scripts/demo_traditional_access.sh
```

### Zero Trust Access

Demonstrates identity-based access and revocation:

```bash
./scripts/demo_zero_trust.sh
```

### Cleanup

Remove all containers and generated files:

```bash
./scripts/cleanup.sh
```

## Client Configuration

### macOS

```bash
# Install the tunneler
brew install openziti/ziti/ziti-tunnel

# Enroll the client
ziti-edge-tunnel enroll ./client.jwt

# Run the tunnel (keep running)
ziti-edge-tunnel run -i client.json
```

### Linux

```bash
# Download and install ziti-edge-tunnel from OpenZiti releases
# Enroll and run as shown above
```

### Testing Access

With the tunnel running:

```bash
# Web service
curl http://web.service

# Database service
psql -h db.service -U appuser -d appdb
```

## Project Structure

```
.
├── docker-compose.yml      # Service definitions
├── .env                    # Environment configuration
├── .gitignore              # Git ignore rules
├── index.html              # Reveal.js presentation
├── scripts/
│   ├── setup_ziti_demo.sh         # Initial configuration
│   ├── demo_traditional_access.sh # Baseline demo
│   ├── demo_zero_trust.sh         # Zero Trust demo
│   └── cleanup.sh                 # Environment cleanup
└── README.md
```

## Known Limitations

### macOS ARM64 (M1/M2/M3)

The `ziti-edge-tunnel` binary may crash with a segmentation fault on Apple Silicon. This is a known issue in the OpenZiti project. Workarounds:

1. Use a Linux VM for client testing
2. Test within Docker containers using the Ziti network
3. Use the Ziti Desktop Edge application

## References

- [NIST SP 800-207 - Zero Trust Architecture](https://csrc.nist.gov/publications/detail/sp/800-207/final)
- [OpenZiti Documentation](https://openziti.io/docs)
- [OpenZiti GitHub](https://github.com/openziti)

## License

MIT License

## Author

Matheus Pereira dos Passos Oliveira  
Graduate Program in Cybersecurity - UFBA
