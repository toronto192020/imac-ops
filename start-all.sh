#!/usr/bin/env bash
# start-all.sh - Start Andrew's full iMac ops stack
# Services: home-status HTTP server, n8n (Docker), Ollama
# Safe to run multiple times - checks before starting

set -euo pipefail

LOG_DIR="$HOME/logs/ops"
mkdir -p "$LOG_DIR"

TS=$(date '+%Y-%m-%d %H:%M:%S')
echo "[$TS] === START-ALL ==="  | tee -a "$LOG_DIR/ops.log"

# ── Helper: get local IP ──────────────────────────────────────────
get_ip() {
  ipconfig getifaddr en0 2>/dev/null || \
  ipconfig getifaddr en1 2>/dev/null || \
  echo "localhost"
}

# ── 1. Kill anything already on port 8080 (prevents server_bind error) ──
echo "[start] Clearing port 8080..."
lsof -ti:8080 | xargs kill -9 2>/dev/null || true
sleep 1

# ── 2. Home-status dashboard server ──────────────────────────────
DASHBOARD_DIR="$HOME/Desktop"
if [ -f "$DASHBOARD_DIR/home-status.html" ]; then
  echo "[start] Starting home-status server on port 8080..."
  nohup /usr/bin/python3 -m http.server 8080 \
    --directory "$DASHBOARD_DIR" \
    --bind 0.0.0.0 \
    > "$LOG_DIR/home-status.log" 2>&1 &
  echo "[start] home-status: http://$(get_ip):8080/home-status.html"
else
  echo "[start] WARN: $DASHBOARD_DIR/home-status.html not found - skipping"
fi

# ── 3. n8n via Docker ────────────────────────────────────────────
if command -v docker &>/dev/null && docker info &>/dev/null 2>&1; then
  if docker ps -q --filter name=n8n | grep -q .; then
    echo "[start] n8n already running - skipping"
  else
    echo "[start] Starting n8n..."
    docker start n8n 2>/dev/null || docker run -d \
      --name n8n \
      --restart unless-stopped \
      -p 5678:5678 \
      -v n8n_data:/home/node/.n8n \
      --env GENERIC_TIMEZONE=Australia/Brisbane \
      n8nio/n8n \
      >> "$LOG_DIR/n8n.log" 2>&1
    echo "[start] n8n: http://localhost:5678"
  fi
else
  echo "[start] Docker not available - skipping n8n"
fi

# ── 4. Ollama ────────────────────────────────────────────────────
if command -v ollama &>/dev/null; then
  if ! pgrep -x ollama &>/dev/null; then
    echo "[start] Starting Ollama..."
    nohup ollama serve > "$LOG_DIR/ollama.log" 2>&1 &
    echo "[start] Ollama: http://localhost:11434"
  else
    echo "[start] Ollama already running"
  fi
else
  echo "[start] Ollama not installed - skipping"
fi

# ── 5. OpenClaw / Tailscale check ────────────────────────────────
if command -v tailscale &>/dev/null; then
  TAIL_IP=$(tailscale ip -4 2>/dev/null || echo "not connected")
  echo "[start] Tailscale IP: $TAIL_IP"
else
  echo "[start] Tailscale not found - install from https://tailscale.com/download"
fi

echo "[$TS] === START-ALL COMPLETE ==="  | tee -a "$LOG_DIR/ops.log"
echo ""
echo "Dashboard : http://$(get_ip):8080/home-status.html"
echo "n8n       : http://localhost:5678"
echo "Ollama    : http://localhost:11434"
echo ""
