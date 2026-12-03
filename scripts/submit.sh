#!/usr/bin/env bash
# Producer side. Usage: GH_TOKEN=... submit.sh <job-id> <folder>
# <folder> holds the sources plus render.sh, which writes its results to ./out/ . Everything becomes PUBLIC on branch job-<id>:
# no keys, no client data. Prints the workflow run id.
set -euo pipefail
ID="$1"; DIR="$2"; REPO="${REPO:-RoidNet-Agent-Rule/roidnet-render}"
[ -f "$DIR/render.sh" ] || { echo "no render.sh in $DIR" >&2; exit 1; }
W=$(mktemp -d); cp -a "$DIR"/. "$W"/; cd "$W"; rm -rf .git out
git init -q -b "job-$ID"; git add -A
git -c user.name="Mohamad Wafaee" -c user.email=mohamad.wafaee@gmail.com commit -q -s -m "job $ID"
git -c credential.helper='!f(){ echo username=x-access-token; echo password=$GH_TOKEN; };f' push -q "https://github.com/$REPO.git" "HEAD:refs/heads/job-$ID"
gh workflow run render.yml --repo "$REPO" -f jobs="[\"$ID\"]" >&2
sleep 8
gh run list --repo "$REPO" --workflow render.yml --limit 1 --json databaseId -q '.[0].databaseId'
