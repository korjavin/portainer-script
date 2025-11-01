# Portainer and Traefik Setup Script

## Overview

This script automates the setup of a new server with Podman, Portainer, and Traefik.

## Prerequisites

*   A new server with SSH access.
*   Podman installed on the server.

## Usage

1.  Copy the `setup.sh` script to the new server.
2.  Make the script executable:

    ```bash
    chmod +x setup.sh
    ```

3.  Set the following environment variables:

    *   `PORTAINER_DOMAIN`: The domain name for your Portainer instance.
    *   `LETSENCRYPT_EMAIL`: Your email address for Let's Encrypt.

4.  Run the script:

    ```bash
    ./setup.sh
    ```

## Example

```bash
export PORTAINER_DOMAIN="portainer.your-domain.com"
export LETSENCRYPT_EMAIL="your-email@example.com"
./setup.sh
```

## What it does

The script performs the following actions:

*   Creates a Podman network named `traefik_default`.
*   Creates Podman volumes named `traefik-certs` and `portainer_data`.
*   Starts a Traefik container with the following configuration:
    *   Publishes ports 80 and 443.
    *   Mounts the Podman socket to be able to discover other containers.
    *   Mounts the `traefik-certs` volume to store Let's Encrypt certificates.
    *   Enables the Docker provider.
    *   Sets up Let's Encrypt for automatic SSL certificate generation.
*   Starts a Portainer container with the following configuration:
    *   Connects to the `traefik_default` network.
    *   Mounts the Podman socket to be able to manage other containers.
    *   Mounts the `portainer_data` volume to persist Portainer data.
    *   Adds labels for Traefik to expose Portainer on the specified domain with HTTPS.
