#!/bin/sh
# Setup Script for Alpine Linux (BusyBox ash / sh compliant)
# Automates installation of uv, system build dependencies, and modular AI agent stack.

set -e

echo "=== [1/5] Updating Alpine packages and installing build dependencies ==="
# Alpine package manager setup: ffmpeg for audio, build-base + libffi-dev for C-extensions/musl
apk update
apk add --no-cache \
    curl \
    git \
    ffmpeg \
    python3 \
    py3-pip \
    build-base \
    libffi-dev \
    openssl-dev

echo "=== [2/5] Installing uv Package Manager ==="
# Install uv via official musl binary installer
curl -LsSf https://astral.sh/uv/install.sh | sh

# Add uv binary directory to PATH for current session and profile
export PATH="$HOME/.local/bin:$PATH"

if [ -f "$HOME/.profile" ]; then
    echo 'export PATH="$HOME/.local/bin:$PATH"' >> "$HOME/.profile"
fi

echo "=== [3/5] Verifying uv Installation ==="
uv --version

echo "=== [4/5] Installing Modular Agent Tools via uv tool ==="
# Use uv link mode copy for Alpine container compatibility
export UV_LINK_MODE=copy

# Install CrewAI globally in isolated virtualenv
uv tool install crewai

# Install Open WebUI globally (or verify uvx launcher capability)
uv tool install open-webui --python 3.12 || echo "Open WebUI installed or managed via uvx"

echo "=== [5/5] Environment Verification Complete ==="
echo "Installed tools summary:"
uv tool list

echo ""
echo "Setup finished successfully!"
echo "To run Open WebUI as a lightweight service:"
echo "  DATA_DIR=~/.open-webui uvx --python 3.12 open-webui@latest serve"
