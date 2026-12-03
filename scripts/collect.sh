#!/usr/bin/env bash
# Producer side. Usage: GH_TOKEN=... collect.sh <job-id> <run-id> <dest-dir>
# Waits for the run, downloads the artifact out-<id> into <dest-dir>, then deletes the artifact and the job branch.
set -euo pipefail
ID="$1"; RUN="$2"; DEST="$3"; REPO="${REPO:-RoidNet-Agent-Rule/roidnet-render}"
gh run watch "$RUN" --repo "$REPO" --exit-status >/dev/null || { echo "run failed: https://github.com/$REPO/actions/runs/$RUN" >&2; exit 1; }
mkdir -p "$DEST"; gh run download "$RUN" --repo "$REPO" -n "out-$ID" -D "$DEST"
AID=$(gh api "repos/$REPO/actions/runs/$RUN/artifacts" -q ".artifacts[]|select(.name==\"out-$ID\")|.id")
[ -n "$AID" ] && gh api -X DELETE "repos/$REPO/actions/artifacts/$AID" >/dev/null
gh api -X DELETE "repos/$REPO/git/refs/heads/job-$ID" >/dev/null
ls -l "$DEST"
