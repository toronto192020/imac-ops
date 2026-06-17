#!/usr/bin/env bash
# enable-tailscale-ssh.sh
# Run this ONCE to enable Tailscale SSH on the iMac.
# After this, you (or Littlebird via a gateway) can SSH in from anywhere.
# Usage: bash enable-tailscale-ssh.sh

set -euo pipefail

echo "[tailscale-ssh] Enabling Tailscale SSH on this machine..."

# Enable Remote Login (macOS SSH server)
sudo systemsetup -setremotelogin on 2>/dev/null || \
  echo "WARN: Could not enable Remote Login via systemsetup - do it in System Settings > General > Sharing > Remote Login"

# Enable Tailscale SSH
sudo tailscale up --ssh

echo ""
echo "[tailscale-ssh] Done."
echo "From any device on your Tailnet, connect with:"
echo "  ssh $(whoami)@$(hostname)"
echo "  OR: tailscale ssh $(whoami)@$(hostname)"
echo ""
echo "Your Tailscale IP:"
tailscale ip -4 2>/dev/null || echo "  (run 'tailscale ip -4' to check)"
