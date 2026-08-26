#!/usr/bin/env bash
#
# Updates the Homebrew tap cask with the SHA256 of the latest release zip.
#
# Usage:
#   ./scripts/update-tap.sh <version> <path-to-zip>
#   ./scripts/update-tap.sh 2.0.0 CaffeinateToggle.zip
#
set -euo pipefail

VERSION="${1:?Usage: update-tap.sh <version> <path-to-zip>}"
ZIP="${2:?Usage: update-tap.sh <version> <path-to-zip>}"

TAP_REPO="${TAP_REPO:-../homebrew-tap}"
CASK_FILE="${TAP_REPO}/Casks/caffeinate-toggle.rb"

[ -f "$ZIP" ] || { echo "Error: $ZIP not found"; exit 1; }
[ -f "$CASK_FILE" ] || { echo "Error: $CASK_FILE not found"; exit 1; }

SHA=$(shasum -a 256 "$ZIP" | awk '{print $1}')

echo "Version: $VERSION"
echo "SHA256:  $SHA"

# Update version
sed -i '' "s/version \".*\"/version \"${VERSION}\"/" "$CASK_FILE"

# Update sha256
sed -i '' "s/sha256 \".*\"/sha256 \"${SHA}\"/" "$CASK_FILE"

echo "Updated ${CASK_FILE}"
echo ""
echo "Next steps:"
echo "  cd ${TAP_REPO}"
echo "  git add -A && git commit -m 'Update caffeinate-toggle to v${VERSION}'"
echo "  git push"
