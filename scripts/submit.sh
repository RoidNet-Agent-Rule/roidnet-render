#!/usr/bin/env bash
# Producer side. Usage: submit.sh <job-id> <folder>   (folder contains sources + render.sh that writes to ./out/)
set -euo pipefail
ID="$1"; DIR="$2"; INBOX="${INBOX:-RoidNet-Agent-Rule/render-inbox}"
tar --zstd -cf /tmp/bundle.tar.zst -C "$DIR" .
gh release create "job-$ID" --repo "$INBOX" --title "job" --notes "" /tmp/bundle.tar.zst
gh workflow run render.yml --repo RoidNet-Agent-Rule/roidnet-render -f jobs="[\"$ID\"]" -f inbox_repo="$INBOX"
echo "later: gh release download done-$ID --repo $INBOX"
