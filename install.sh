#!/usr/bin/env bash
set -euo pipefail

APP_NAME="CaffeinateToggle"
BUNDLE_ID="com.riedisi.caffeinate-toggle"
INSTALL_DIR="${HOME}/Applications"
APP_PATH="${INSTALL_DIR}/${APP_NAME}.app"
LAUNCH_AGENT_LABEL="com.riedisi.caffeinate-on-ac"
LAUNCH_AGENT_DIR="${HOME}/Library/LaunchAgents"
LAUNCH_AGENT_PATH="${LAUNCH_AGENT_DIR}/${LAUNCH_AGENT_LABEL}.plist"

# --- Helpers ---------------------------------------------------------------

info()  { printf '\033[1;34m==>\033[0m \033[1m%s\033[0m\n' "$*"; }
warn()  { printf '\033[1;33mWarning:\033[0m %s\n' "$*"; }
error() { printf '\033[1;31mError:\033[0m %s\n' "$*" >&2; exit 1; }

require() {
    command -v "$1" >/dev/null 2>&1 || error "'$1' is required but not found."
}

# --- Preflight -------------------------------------------------------------

require swift
require iconutil

SCRIPT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
cd "$SCRIPT_DIR"

# --- Build -----------------------------------------------------------------

info "Building ${APP_NAME} (release)..."
swift build -c release

BINARY=".build/release/${APP_NAME}"
[ -f "$BINARY" ] || error "Build failed: binary not found at ${BINARY}"

# --- App Bundle ------------------------------------------------------------

info "Creating app bundle at ${APP_PATH}..."
mkdir -p "${APP_PATH}/Contents/MacOS"
mkdir -p "${APP_PATH}/Contents/Resources"

cp "$BINARY" "${APP_PATH}/Contents/MacOS/${APP_NAME}"

cat > "${APP_PATH}/Contents/Info.plist" <<PLIST
<?xml version="1.0" encoding="UTF-8"?>
<!DOCTYPE plist PUBLIC "-//Apple//DTD PLIST 1.0//EN"
  "http://www.apple.com/DTDs/PropertyList-1.0.dtd">
<plist version="1.0">
<dict>
    <key>CFBundleExecutable</key>
    <string>${APP_NAME}</string>
    <key>CFBundleIdentifier</key>
    <string>${BUNDLE_ID}</string>
    <key>CFBundleName</key>
    <string>${APP_NAME}</string>
    <key>CFBundleVersion</key>
    <string>2.0</string>
    <key>CFBundleShortVersionString</key>
    <string>2.0</string>
    <key>CFBundleIconFile</key>
    <string>AppIcon</string>
    <key>LSUIElement</key>
    <true/>
</dict>
</plist>
PLIST

# --- App Icon --------------------------------------------------------------

info "Generating app icon..."
ICONSET_DIR="/tmp/AppIcon.iconset"
ICNS_PATH="${APP_PATH}/Contents/Resources/AppIcon.icns"

# Reuse generate_icon.swift but override the output path
ICON_SCRIPT=$(mktemp /tmp/gen_icon_XXXXXX.swift)
sed "s|let icnsOutput.*|let icnsOutput = \"${ICNS_PATH}\"|" generate_icon.swift > "$ICON_SCRIPT"
swift "$ICON_SCRIPT" && rm -f "$ICON_SCRIPT" || {
    warn "Icon generation failed. The app will work without a custom icon."
    rm -f "$ICON_SCRIPT"
}

# --- Launch Agent ----------------------------------------------------------

info "Installing Launch Agent..."
mkdir -p "$LAUNCH_AGENT_DIR"

cat > "$LAUNCH_AGENT_PATH" <<PLIST
<?xml version="1.0" encoding="UTF-8"?>
<!DOCTYPE plist PUBLIC "-//Apple//DTD PLIST 1.0//EN"
  "http://www.apple.com/DTDs/PropertyList-1.0.dtd">
<plist version="1.0">
<dict>
    <key>Label</key>
    <string>${LAUNCH_AGENT_LABEL}</string>
    <key>ProgramArguments</key>
    <array>
        <string>/usr/bin/caffeinate</string>
        <string>-disu</string>
    </array>
    <key>RunAtLoad</key>
    <false/>
    <key>KeepAlive</key>
    <false/>
</dict>
</plist>
PLIST

# --- Done ------------------------------------------------------------------

info "Installation complete!"
echo ""
echo "  App:          ${APP_PATH}"
echo "  LaunchAgent:  ${LAUNCH_AGENT_PATH}"
echo ""
echo "  To launch:    open '${APP_PATH}'"
echo ""
echo "  Accessibility permission required for Mouse Jiggle & Auto-Approve:"
echo "    System Settings > Privacy & Security > Accessibility"
echo "    Add ${APP_NAME}.app and enable the toggle."
echo ""
