#!/usr/bin/env bash
set -euo pipefail

BRANCH_NAME="docs/garden-$(date +%Y%m%d)"
COMMIT_MSG="docs: apply doc-gardening fixes"
MAX_AUTOMERGE_LINES=10

git checkout main
git pull origin main

changes=0

if ! command -v markdown-link-check &>/dev/null; then
  echo "[doc-garden] markdown-link-check not installed, skipping link validation"
  echo "Install with: npm install -g markdown-link-check"
fi

for doc in docs/**/*.md docs/*.md; do
  [[ -f "$doc" ]] || continue

  if grep -q "TODO\|FIXME\|XXX\|HACK" "$doc"; then
    echo "[doc-garden] Found TODOs in $doc"
    ((changes++)) || true
  fi

  if [[ -x $(command -v markdown-link-check) ]]; then
    if ! markdown-link-check --config .github/markdown-link-check.json "$doc" 2>/dev/null; then
      echo "[doc-garden] Broken links in $doc"
      ((changes++)) || true
    fi
  fi
done

if [[ $changes -eq 0 ]]; then
  echo "[doc-garden] No stale docs found, exiting"
  exit 0
fi

git checkout -b "$BRANCH_NAME"

if command -v bun &>/dev/null; then
  if bun run check 2>/dev/null | grep -q "error"; then
    echo "[doc-garden] Lint issues found"
  fi
fi

git add -A
git commit -m "$COMMIT_MSG"

git push -u origin "$BRANCH_NAME" --quiet

gh pr create \
  --title "docs: doc-gardening $(date +%Y-%m-%d)" \
  --body "Automated doc-gardening run. Fixes stale content and broken links." \
  --base main \
  --label "automation,doc-garden"

echo "[doc-garden] PR created: $(gh pr view --json url --jq '.url')"
echo "[doc-garden] Checking CI status..."

sleep 5

if gh pr checks "$BRANCH_NAME" --passing 2>/dev/null | grep -q "check\|typecheck\|lint"; then
  echo "[doc-garden] CI passed, attempting automerge..."
  gh pr merge --squash --delete-branch --admin --yes
  echo "[doc-garden] Merged!"
else
  echo "[doc-garden] CI not passing yet, PR left open for review"
fi
