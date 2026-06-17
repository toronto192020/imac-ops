#!/usr/bin/env bash
# install.sh - ONE-COMMAND setup for Andrew's iMac ops stack
# Run this ONCE to install everything and register the LaunchAgent
# Usage: bash install.sh

set -euo pipefail

USER_HOME="$HOME"
USER_NAME="$(whoami)"
OPS_DIR="$USER_HOME/tools/imac-ops"
LOG_DIR="$USER_HOME/logs/ops"
LA_DIR="$USER_HOME/Library/LaunchAgents"
LA_LABEL="com.${USER_NAME}.ops"

echo "[install] Setting up imac-ops for user: $USER_NAME"
mkdir -p "$OPS_DIR" "$LOG_DIR" "$LA_DIR"

# Copy scripts to tools dir
cp start-all.sh restart-all.sh status.sh "$OPS_DIR/"
chmod +x "$OPS_DIR"/*.sh

# Write LaunchAgent plist dynamically with correct paths
cat > "$LA_DIR/${LA_LABEL}.plist" <<EOF
<?xml version="1.0" encoding="UTF-8"?>
<!DOCTYPE plist PUBLIC "-//Apple//DTD PLIST 1.0//EN" "http://www.apple.com/DTDs/PropertyList-1.0.dtd">
<plist version="1.0">
<dict>
    <key>Label</key>
    <string>${LA_LABEL}</string>
    <key>ProgramArguments</key>
    <array>
        <string>/bin/bash</string>
        <string>${OPS_DIR}/start-all.sh</string>
    </array>
    <key>RunAtLoad</key>
    <true/>
    <key>KeepAlive</key>
    <false/>
    <key>StartInterval</key>
    <integer>300</integer>
    <key>StandardOutPath</key>
    <string>${LOG_DIR}/launchagent-out.log</string>
    <key>StandardErrorPath</key>
    <string>${LOG_DIR}/launchagent-err.log</string>
</dict>
</plist>
EOF

# Load it now (and it will auto-load on every boot)
launchctl unload "$LA_DIR/${LA_LABEL}.plist" 2>/dev/null || true
launchctl load -w "$LA_DIR/${LA_LABEL}.plist"

echo ""
echo "[install] Done. LaunchAgent registered: ${LA_LABEL}"
echo "[install] Scripts installed to: $OPS_DIR"
echo "[install] Logs: $LOG_DIR"
echo ""
echo "Commands:"
echo "  bash $OPS_DIR/start-all.sh      # start everything"
echo "  bash $OPS_DIR/restart-all.sh   # kill + restart"
echo "  bash $OPS_DIR/status.sh         # check what's running"
echo ""
