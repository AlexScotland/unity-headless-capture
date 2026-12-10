#!/bin/bash
# Claim the Personal seat on this machine using the CLI's saved token.
# Usage: activate-seat.sh [editor-dir]
set -u
ED=${1:-/workspace/unity/editor}
CLIENT="$ED/Editor/Data/Resources/Licensing/Client/Unity.Licensing.Client"
TOKEN=$(python3 -c "
import json,glob,sys
for p in glob.glob('/root/.local/share/unity-keyring/credentials.json'):
    d=json.load(open(p))
    for k,v in d.get('entries',{}).items():
        if 'auth-tokens' in k:
            e=json.loads(v); print(e.get('accessToken','')); sys.exit(0)
print('', file=sys.stderr); sys.exit(1)
" 2>/dev/null) || { echo "no saved token; run auth-login.sh first"; exit 1; }
echo "token len ${#TOKEN} (value not printed)"
"$CLIENT" --activate-all --include-personal --accessToken "$TOKEN" 2>&1 | head -4
"$CLIENT" --showEntitlements 2>&1 | head -4
