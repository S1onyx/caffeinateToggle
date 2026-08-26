#!/usr/bin/env bash
set -euo pipefail

APP_NAME="CaffeinateToggle"
APP_PATH="${HOME}/Applications/${APP_NAME}.app"
LAUNCH_AGENT_LABEL="com.riedisi.caffeinate-on-ac"
LAUNCH_AGENT_PATH="${HOME}/Library/LaunchAgents/${LAUNCH_AGENT_LABEL}.plist"

info()  { printf '\033[1;34m==>\033[0m \033[1m%s\033[0m\n' "$*"; }
warn()  { printf '\033[1;33mWarning:\033[0m %s\n' "$*"; }

# --- Stop running processes ------------------------------------------------

info "Stopping caffeinate if running..."
launchctl unload "$LAUNCH_AGENT_PATH" 2>/dev/null || true
pkill -f "caffeinate -disu" 2>/dev/null || true

# --- Remove Launch Agent ---------------------------------------------------

if [ -f "$LAUNCH_AGENT_PATH" ]; then
    info "Removing Launch Agent..."
    rm "$LAUNCH_AGENT_PATH"
else
    warn "Launch Agent not found at ${LAUNCH_AGENT_PATH}"
fi

# --- Remove App Bundle -----------------------------------------------------

if [ -d "$APP_PATH" ]; then
    info "Removing app bundle..."
    rm -rf "$APP_PATH"
else
    warn "App not found at ${APP_PATH}"
fi

# --- Done ------------------------------------------------------------------

info "Uninstall complete."
echo ""
echo "  Note: You may want to remove CaffeinateToggle from"
echo "  System Settings > Privacy & Security > Accessibility"
echo ""
