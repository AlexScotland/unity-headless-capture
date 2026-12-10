#!/bin/bash
# Headless Unity sign-in for Google-auth accounts. Prints the sign-in URL, waits for the
# user to complete it in ANY browser that has their Unity session, then verifies.
# The wait window is ~2 minutes: tell the human to be ready BEFORE running.
set -u
LOG=${1:-/tmp/unity-auth-login.log}
rm -f "$LOG"
unity auth login --insecure-storage >"$LOG" 2>&1 &
PID=$!
for i in $(seq 1 30); do
  URL=$(grep -oE 'https://services\.api\.unity\.com[^ ]*' "$LOG" 2>/dev/null | head -1)
  [ -n "$URL" ] && break
  sleep 1
done
[ -z "$URL" ] && { echo "no sign-in URL appeared; log:"; tail -3 "$LOG"; exit 1; }
echo "SIGN IN NOW (within ~2 min) in a browser that has the Unity account:"
echo "$URL"
for i in $(seq 1 150); do
  sleep 1
  grep -q "Signed in as" /root/.config/unityhub/logs/cli-log.json 2>/dev/null && break
  kill -0 $PID 2>/dev/null || break
done
timeout 20 unity auth status 2>/dev/null | head -2
