#!/usr/bin/env bash
# restart-all.sh - Kill everything and restart cleanly
# Use this when something is hung or misbehaving

set -euo pipefail

LOG_DIR="$HOME/logs/ops"
mkdir -p "$LOG_DIR"

TS=$(date '+%Y-%m-%d %H:%M:%S')
echo "[$TS] === RESTART-ALL ===" | tee -a "$LOG_DIR/ops.log"

echo "[restart] Killing home-status server..."
lsof -ti:8080 | xargs kill -9 2>/dev/null || true

echo "[restart] Stopping n8n container..."
docker stop n8n 2>/dev/null || true

echo "[restart] Killing Ollama..."
pkill -x ollama 2>/dev/null || true

echo "[restart] Waiting 3 seconds for clean shutdown..."
sleep 3

echo "[restart] Relaunching all services..."
bash "$(dirname "$0")/start-all.sh"
