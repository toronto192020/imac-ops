#!/usr/bin/env bash
# skyvern-setup.sh - Install and start Skyvern self-hosted
# Skyvern = AI-powered browser automation (Centrelink, BlueCare, ABB portals etc)
# Docs: https://www.skyvern.com/docs/developers/self-hosted/overview

set -euo pipefail

echo "[skyvern] Setting up Skyvern self-hosted..."

# Requires: Docker, Python 3.11+, poetry
if ! command -v docker &>/dev/null; then
  echo "ERROR: Docker required. Install from https://docker.com"
  exit 1
fi

# Clone Skyvern if not already present
SKYVERN_DIR="$HOME/tools/skyvern"
if [ ! -d "$SKYVERN_DIR" ]; then
  echo "[skyvern] Cloning Skyvern repo..."
  git clone https://github.com/skyvern-ai/skyvern.git "$SKYVERN_DIR"
fi

cd "$SKYVERN_DIR"

# Copy env template
if [ ! -f ".env" ]; then
  cp .env.example .env
  echo ""
  echo "[skyvern] IMPORTANT: Edit $SKYVERN_DIR/.env and add your LLM API key before proceeding"
  echo "  Required: OPENAI_API_KEY or ANTHROPIC_API_KEY"
  echo ""
fi

# Start via Docker Compose
echo "[skyvern] Starting Skyvern via Docker Compose..."
docker compose up -d

echo ""
echo "[skyvern] Skyvern UI: http://localhost:8080"
echo "[skyvern] Skyvern API: http://localhost:8000"
echo ""
echo "Use Claude Code in the skyvern dir to write custom workflows:"
echo "  cd $SKYVERN_DIR && claude"
echo ""
