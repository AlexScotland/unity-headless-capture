#!/bin/bash
# Check/install headless-capture prerequisites on Linux. Usage: env-check.sh [editor-dir]
set -u
missing=""
for b in Xvfb ffmpeg xdotool curl python3; do command -v $b >/dev/null || missing="$missing $b"; done
if [ -n "$missing" ]; then
  echo "missing:$missing — installing via apt (needs root)..."
  apt-get install -y -qq xvfb ffmpeg xdotool curl >/dev/null 2>&1 || { echo "apt failed; install manually:$missing"; exit 1; }
fi
EDITOR_DIR=${1:-}
[ -z "$EDITOR_DIR" ] && for d in /workspace/unity/editor /Applications/Unity/Hub/Editor/*/Contents; do [ -x "$d/Editor/Unity" ] || [ -x "$d/Unity" ] && EDITOR_DIR=$d && break; done
echo "editor: ${EDITOR_DIR:-<not found>}"
CLI=$(command -v unity || true)
[ -z "$CLI" ] && for d in /workspace/unity/unity-cli/bin "$HOME/.local/bin"; do [ -x "$d/unity" ] && CLI=$d/unity && break; done
echo "unity cli: ${CLI:-<not installed: curl -s https://unity.com/install.sh | bash>}"
echo "auth: $(timeout 20 ${CLI:-unity} auth status 2>/dev/null | head -1)"
echo "entitlements: $(timeout 20 "$EDITOR_DIR/Editor/Data/Resources/Licensing/Client/Unity.Licensing.Client" --showEntitlements 2>/dev/null | head -2 | tr '\n' ' ')"
echo "xvfb :99: $(pgrep -f 'Xvfb :99' >/dev/null && echo up || echo down)"
