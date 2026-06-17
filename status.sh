#!/usr/bin/env bash
# status.sh - Show what's running and what's not

echo ""
echo "=== iMac Ops Stack Status ==="
echo ""

# home-status server
if lsof -i:8080 &>/dev/null; then
  IP=$(ipconfig getifaddr en0 2>/dev/null || echo 'localhost')
  echo "  [OK] home-status   http://$IP:8080/home-status.html"
else
  echo "  [--] home-status   NOT running (port 8080 free)"
fi

# n8n
if docker ps --filter name=n8n --filter status=running | grep -q n8n 2>/dev/null; then
  echo "  [OK] n8n           http://localhost:5678"
else
  echo "  [--] n8n           NOT running"
fi

# Ollama
if pgrep -x ollama &>/dev/null; then
  echo "  [OK] Ollama        http://localhost:11434"
else
  echo "  [--] Ollama        NOT running"
fi

# Tailscale
if command -v tailscale &>/dev/null; then
  TAIL_IP=$(tailscale ip -4 2>/dev/null || echo 'disconnected')
  TAIL_ST=$(tailscale status --json 2>/dev/null | python3 -c "import sys,json; d=json.load(sys.stdin); print(d.get('BackendState','?'))" 2>/dev/null || echo '?')
  echo "  [TS] Tailscale     $TAIL_IP ($TAIL_ST)"
else
  echo "  [--] Tailscale     not installed"
fi

# Skyvern
if docker ps --filter name=skyvern --filter status=running | grep -q skyvern 2>/dev/null; then
  echo "  [OK] Skyvern       http://localhost:8080 (Docker)"
else
  echo "  [--] Skyvern       NOT running"
fi

echo ""

# Last 10 ops log lines
LOG="$HOME/logs/ops/ops.log"
if [ -f "$LOG" ]; then
  echo "--- Last ops events ---"
  tail -10 "$LOG"
fi
echo ""
