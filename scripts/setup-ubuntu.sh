#!/usr/bin/env bash
set -Eeuo pipefail

# Preserve the account that invoked sudo, so it can use Docker after re-login.
TARGET_USER="${SUDO_USER:-}"
if [[ -z "${TARGET_USER}" || "${TARGET_USER}" == "root" ]]; then
  TARGET_USER=""
fi

# Updating Ubuntu packages
apt-get update
DEBIAN_FRONTEND=noninteractive apt-get upgrade -y

# Installing required utilities
apt-get install -y ca-certificates curl git jq

# Configuring the official Docker APT repository
install -m 0755 -d /etc/apt/keyrings
curl -fsSL https://download.docker.com/linux/ubuntu/gpg \
  -o /etc/apt/keyrings/docker.asc
chmod a+r /etc/apt/keyrings/docker.asc

cat > /etc/apt/sources.list.d/docker.sources <<EOF
Types: deb
URIs: https://download.docker.com/linux/ubuntu
Suites: noble
Components: stable
Architectures: amd64
Signed-By: /etc/apt/keyrings/docker.asc
EOF

# Installing Docker Engine and Docker Compose plugin
apt-get update
apt-get install -y \
  docker-ce \
  docker-ce-cli \
  containerd.io \
  docker-buildx-plugin \
  docker-compose-plugin

# Enabling and starting Docker
systemctl enable --now docker

if [[ -n "${TARGET_USER}" ]]; then
  usermod -aG docker "${TARGET_USER}"
fi

# Verifying installation
docker --version
docker compose version
git --version
systemctl --no-pager --full status docker | sed -n '1,12p'

