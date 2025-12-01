# Docker Setup for Proca Widget

This document provides instructions for running the Proca widget application using Docker.

## Prerequisites

- Docker Engine 20.10.0 or higher
- Docker Compose 2.0.0 or higher
- At least 2GB of available RAM
- At least 5GB of available disk space

## Quick Start

### Development Mode

1. Clone the repository and navigate to the project directory:
```bash
git clone https://github.com/TechToThePeople/proca
cd proca
```

2. Copy the environment example file:
```bash
cp .env.example .env
```

3. Edit `.env` and configure your settings:
```bash
# Required: Your Proca API credentials
AUTH_USER=youremail@example.org
AUTH_PASSWORD=your_password

# Optional: API endpoint (defaults to https://api.proca.app/api)
REACT_APP_API_URL=https://api.proca.app/api

# Optional: Stripe public key for payment integration
REACT_APP_STRIPE_PUBLIC_KEY=pk_test_XXXXXXXXXXXXXXXXXXXXXXX
```

4. Start the development server:
```bash
docker-compose up app
```

The application will be available at `http://localhost:3000`

### Production Mode

To run the production build with nginx:

```bash
docker-compose --profile production up production
```

The production application will be available at `http://localhost:8080`

## Available Services

### app (Development)
- **Purpose**: Development server with hot-reload
- **Port**: 3000
- **Command**: `npm run start`
- **Volumes**: Source code is mounted for live updates

### worker (Background Processes)
- **Purpose**: Runs background subscription workers
- **Port**: None (internal service)
- **Command**: `node ./bin/subscription.js`

### production (Production Build)
- **Purpose**: Optimized production build with nginx
- **Port**: 8080 (mapped to 80 internally)
- **Features**: Gzip compression, static asset caching, security headers

## Common Commands

### Start development environment
```bash
docker-compose up app
```

### Start development with worker
```bash
docker-compose up app worker
```

### Run in detached mode (background)
```bash
docker-compose up -d app
```

### View logs
```bash
docker-compose logs -f app
```

### Stop all services
```bash
docker-compose down
```

### Rebuild containers
```bash
docker-compose build --no-cache
```

### Execute commands inside container
```bash
# Run npm commands
docker-compose exec app npm run build

# Pull widget configuration
docker-compose exec app npx proca widget pull -i 42

# Push widget configuration
docker-compose exec app npx proca widget push -i 42

# Access shell
docker-compose exec app sh
```

### Clean up everything (including volumes)
```bash
docker-compose down -v
```

## Building Specific Targets

The Dockerfile uses multi-stage builds with different targets:

### Development Build
```bash
docker build --target development -t proca-dev .
docker run -p 3000:3000 -v $(pwd):/app proca-dev
```

### Production Build
```bash
docker build --target production -t proca-prod .
docker run -p 8080:80 proca-prod
```

### Worker Build
```bash
docker build --target worker -t proca-worker .
docker run proca-worker
```

## Environment Variables

The following environment variables can be configured in your `.env` file:

| Variable | Description | Default |
|----------|-------------|---------|
| `REACT_APP_API_URL` | Proca API endpoint | `https://api.proca.app/api` |
| `REACT_APP_CONFIG_FOLDER` | Configuration folder path | `config` |
| `REACT_APP_STRIPE_PUBLIC_KEY` | Stripe public key | - |
| `AUTH_USER` | Proca API username | - |
| `AUTH_PASSWORD` | Proca API password | - |
| `PUBLIC_URL` | Public URL for assets | - |
| `REACT_APP_NAME` | Application name | `@proca/widget` |

## Volume Mounts

In development mode, the following directories are mounted:

- `.:/app` - Source code (for hot-reload)
- `/app/node_modules` - Node modules (isolated from host)

## Networking

All services communicate through the `proca-network` bridge network. This allows:
- Service-to-service communication by service name
- Isolation from other Docker networks
- Easy addition of new services (e.g., databases, cache)

## Troubleshooting

### Port already in use
If port 3000 or 8080 is already in use, modify `docker-compose.yml`:
```yaml
ports:
  - "3001:3000"  # Use port 3001 instead
```

### Permission issues
If you encounter permission errors with volumes:
```bash
# Linux/Mac: Fix ownership
sudo chown -R $USER:$USER .

# Or run container as current user
docker-compose run --user $(id -u):$(id -g) app npm install
```

### Container fails to start
Check logs for errors:
```bash
docker-compose logs app
```

### Clear cache and rebuild
```bash
docker-compose down -v
docker-compose build --no-cache
docker-compose up
```

### npm install fails
The build process includes native module compilation. Ensure you have enough memory:
```bash
# Increase Docker memory limit in Docker Desktop settings
# Recommended: 4GB minimum
```

## Production Deployment

For production deployment, consider:

1. **Use environment-specific .env files**:
```bash
docker-compose --env-file .env.production up
```

2. **Enable HTTPS**: Place nginx behind a reverse proxy (nginx, Caddy, Traefik) with SSL

3. **Resource limits**: Add resource constraints in docker-compose.yml:
```yaml
deploy:
  resources:
    limits:
      cpus: '2'
      memory: 2G
```

4. **Health checks**: Add health checks for monitoring:
```yaml
healthcheck:
  test: ["CMD", "wget", "--quiet", "--tries=1", "--spider", "http://localhost/health"]
  interval: 30s
  timeout: 10s
  retries: 3
```

5. **Logging**: Configure log drivers for centralized logging

## Integration with CI/CD

Example GitHub Actions workflow:

```yaml
name: Docker Build

on: [push]

jobs:
  build:
    runs-on: ubuntu-latest
    steps:
      - uses: actions/checkout@v2
      - name: Build Docker image
        run: docker build --target production -t proca-widget .
      - name: Run tests
        run: docker run proca-widget npm test
```

## Additional Resources

- [Docker Documentation](https://docs.docker.com/)
- [Docker Compose Documentation](https://docs.docker.com/compose/)
- [Proca Documentation](https://doc.proca.app/welcome)
- [Main README](./README.md)
