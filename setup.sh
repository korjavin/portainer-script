#!/bin/bash

# Exit on error
set -e

# Variables
export PORTAINER_DOMAIN=${PORTAINER_DOMAIN:-"portainer.localhost"}
export LETSENCRYPT_EMAIL=${LETSENCRYPT_EMAIL:-"you@example.com"}

# Install Podman
if ! command -v podman &> /dev/null
then
    echo "Podman could not be found, please install it first."
    exit 1
fi

# Create network
podman network create traefik_default || true

# Create volumes
podman volume create traefik-certs || true
podman volume create portainer_data || true

# Start Traefik
podman run -d \\
  --name traefik \\
  --network traefik_default \\
  --restart=always \\
  -p 80:80 \\
  -p 443:443 \\
  -v /var/run/podman/podman.sock:/var/run/docker.sock:ro \\
  -v traefik-certs:/etc/traefik/acme \\
  docker.io/library/traefik:v2.10 \\
  --providers.docker=true \\
  --providers.docker.exposedbydefault=false \\
  --entrypoints.web.address=:80 \\
  --entrypoints.websecure.address=:443 \\
  --certificatesresolvers.myresolver.acme.email=$LETSENCRYPT_EMAIL \\
  --certificatesresolvers.myresolver.acme.storage=/etc/traefik/acme/acme.json \\
  --certificatesresolvers.myresolver.acme.tlschallenge=true

# Start Portainer
podman run -d \\
  --name portainer \\
  --network traefik_default \\
  --restart=always \\
  -v /var/run/podman/podman.sock:/var/run/docker.sock \\
  -v portainer_data:/data \\
  --label "traefik.enable=true" \\
  --label "traefik.http.routers.portainer.rule=Host(\`$PORTAINER_DOMAIN\`)" \\
  --label "traefik.http.routers.portainer.entrypoints=websecure" \\
  --label "traefik.http.routers.portainer.tls.certresolver=myresolver" \\
  --label "traefik.http.services.portainer.loadbalancer.server.port=9000" \\
  docker.io/portainer/portainer-ce:latest

echo "Setup complete!"
echo "Portainer: https://$PORTAINER_DOMAIN"
