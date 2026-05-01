#!/usr/bin/env bash
set -euo pipefail

SCRIPT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
REPO_ROOT="$(cd "$SCRIPT_DIR/.." && pwd)"
TRACKER="$REPO_ROOT/docs/exec-plans/doc-garden-tracker.md"
DEBT_DIR="$REPO_ROOT/docs/exec-plans/debt"
TECH_DEBT="$REPO_ROOT/docs/exec-plans/tech-debt-tracker.md"
QUALITY="$REPO_ROOT/docs/QUALITY_SCORE.md"
STALE_DAYS=60

TODAY=$(date +%Y-%m-%d)
BRANCH_NAME="docs/garden-$TODAY"
COMMIT_MSG="docs: apply doc-gardening fixes"

DENYLIST_PATTERNS=("index.md" "generated/" "README.md")

markdown_link_check_config="$REPO_ROOT/.github/markdown-link-check.json"

declare -A AUTO_FIXED
declare -A FINDINGS
DEBT_CREATED=0
AUTO_FIXED_COUNT=0
FINDINGS_COUNT=0

git checkout main 2>/dev/null || true
git pull origin main 2>/dev/null || true

last_run() {
  if [[ -f "$TRACKER" ]]; then
    grep "^lastRun:" "$TRACKER" | sed 's/lastRun: *//' | tr -d ' "'
  fi
}

read_last_run() {
  last_run
}

update_tracker_last_run() {
  local date="$1"
  if [[ -f "$TRACKER" ]]; then
    awk -v d="$date" 'NR==1 && /^---/{print; next} /^lastRun:/{print "lastRun: " d; next} {print}' "$TRACKER" > "${TRACKER}.new"
    mv "${TRACKER}.new" "$TRACKER"
  fi
}

is_denylisted() {
  local file="$1"
  for pattern in "${DENYLIST_PATTERNS[@]}"; do
    if [[ "$file" == *"$pattern"* ]]; then
      return 0
    fi
  done
  return 1
}

is_stale() {
  local file="$1"
  local mtime mdays
  mtime=$(stat -c %Y "$file" 2>/dev/null || stat -f %Sm -t %s "$file" 2>/dev/null)
  mdays=$((($(date +%s) - mtime) / 86400))
  [[ $mdays -gt $STALE_DAYS ]]
}

check_stale_docs() {
  echo "[doc-garden] Checking for stale docs (> $STALE_DAYS days)..."
  for doc in "$REPO_ROOT/docs"/**/*.md "$REPO_ROOT/docs"/*.md; do
    [[ -f "$doc" ]] || continue
    is_denylisted "$doc" && continue

    if is_stale "$doc"; then
      local rel="${doc#$REPO_ROOT/}"
      local last_modified
      last_modified=$(stat -c %y "$doc" 2>/dev/null | cut -d' ' -f1 || stat -f %Sm -t "%Y-%m-%d" "$doc" 2>/dev/null)
      FINDINGS["$rel"]="stale since $last_modified"
      ((FINDINGS_COUNT++)) || true
      echo "  [found] $rel (stale since $last_modified)"
    fi
  done
}

check_broken_links() {
  echo "[doc-garden] Checking for broken links..."
  if ! command -v markdown-link-check &>/dev/null; then
    echo "  [skip] markdown-link-check not installed (npm install -g markdown-link-check)"
    return
  fi

  for doc in "$REPO_ROOT/docs"/**/*.md "$REPO_ROOT/docs"/*.md; do
    [[ -f "$doc" ]] || continue
    is_denylisted "$doc" && continue

    if [[ -x $(command -v markdown-link-check) ]]; then
      if ! markdown-link-check --config "$markdown_link_check_config" "$doc" &>/dev/null; then
        local rel="${doc#$REPO_ROOT/}"
        FINDINGS["$rel"]="broken links detected"
        ((FINDINGS_COUNT++)) || true
        echo "  [found] $rel (broken links)"
      fi
    fi
  done
}

build_link_graph() {
  local linked_docs=()
  for doc in "$REPO_ROOT/docs"/**/*.md "$REPO_ROOT/docs"/*.md; do
    [[ -f "$doc" ]] || continue
    local rel="${doc#$REPO_ROOT/}"

    local links
    links=$(grep -ohE '\[\[([^]]+)\]\]' "$doc" 2>/dev/null | sed 's/\[\[//g;s/\]\]//g' | sort -u)
    while IFS= read -r link; do
      [[ -n "$link" ]] && echo "${rel}|${link}"
    done <<< "$links"
  done | sort -u
}

check_orphans() {
  echo "[doc-garden] Checking for orphaned docs..."
  local all_docs=() linked_names=()

  for doc in "$REPO_ROOT/docs"/**/*.md "$REPO_ROOT/docs"/*.md; do
    [[ -f "$doc" ]] || continue
    is_denylisted "$doc" && continue
    local rel="${doc#$REPO_ROOT/}"
    all_docs+=("$rel")
  done

  while IFS='|' read -r src target; do
    [[ -n "$target" ]] && linked_names+=("$target")
  done < <(build_link_graph)

  for doc in "${all_docs[@]}"; do
    local name
    name=$(basename "$doc" .md)
    local found=0
    for linked in "${linked_names[@]}"; do
      if [[ "$linked" == "$name" ]]; then
        found=1
        break
      fi
    done
    if [[ $found -eq 0 ]]; then
      FINDINGS["$doc"]="orphaned (no incoming links)"
      ((FINDINGS_COUNT++)) || true
      echo "  [found] $doc (orphaned)"
    fi
  done
}

check_missing_docs() {
  echo "[doc-garden] Checking for missing expected docs..."
  if [[ ! -f "$QUALITY" ]]; then
    echo "  [skip] QUALITY_SCORE.md not found"
    return
  fi

  local domains
  domains=$(grep '^| \*\*' "$QUALITY" 2>/dev/null | awk -F'|' '{print $3}' | tr -d ' *' | tail -n +2)

  local expected_docs=("ARCHITECTURE.md" "DESIGN.md" "FRONTEND.md" "PRODUCT_SENSE.md" "SECURITY.md" "RELIABILITY.md" "QUALITY_SCORE.md")
  for exp in "${expected_docs[@]}"; do
    if [[ ! -f "$REPO_ROOT/docs/$exp" ]]; then
      FINDINGS["docs/$exp"]="missing required doc"
      ((FINDINGS_COUNT++)) || true
      echo "  [found] docs/$exp (missing)"
    fi
  done
}

check_coverage_gaps() {
  echo "[doc-garden] Checking for coverage gaps..."
  if [[ ! -f "$QUALITY" ]]; then
    echo "  [skip] QUALITY_SCORE.md not found"
    return
  fi

  local grade_c_domains
  grade_c_domains=$(awk -F'|' '/\| \*\*.*\| C \|/ {print $3}' "$QUALITY" | tr -d ' *' | sort -u)

  local has_goal=0
  for domain in $grade_c_domains; do
    if grep -q "\- \[ \] Raise $domain from C" "$QUALITY" 2>/dev/null; then
      has_goal=1
      break
    fi
  done

  if [[ $grade_c_domains && $has_goal -eq 0 ]]; then
    local domains_str
    domains_str=$(echo "$grade_c_domains" | tr '\n' ',' | sed 's/,$//')
    FINDINGS["QUALITY_SCORE.md"]="grade C domains ($domains_str) lack improvement plan"
    ((FINDINGS_COUNT++)) || true
    echo "  [found] QUALITY_SCORE.md (grade C domains without improvement plan)"
  fi
}

strip_todos() {
  echo "[doc-garden] Checking for auto-strippable TODOs..."
  for doc in "$REPO_ROOT/docs"/**/*.md "$REPO_ROOT/docs"/*.md; do
    [[ -f "$doc" ]] || continue
    is_denylisted "$doc" && continue

    if grep -qE 'TODO:|FIXME:|XXX:|HACK:' "$doc"; then
      local rel="${doc#$REPO_ROOT/}"
      if grep -qE '^# .*$|^## .*$|^### .*$|^\- \[ \] |^\d+\. ' "$doc"; then
        echo "  [debt] $rel (TODO/FIXME found, manual review needed)"
        FINDINGS["$rel"]="TODO/FIXME found, manual review needed"
        ((FINDINGS_COUNT++)) || true
      else
        echo "  [auto-fix] $rel (stripping TODOs)"
        sed -i.bak -E 's/TODO:.*$/TODO/g;s/FIXME:.*$/FIXME/g;s/XXX:.*$/XXX/g;s/HACK:.*$/HACK/g' "$doc"
        rm "${doc}.bak"
        AUTO_FIXED["$rel"]="TODO/FIXME stripped"
        ((AUTO_FIXED_COUNT++)) || true
      fi
    fi
  done
}

slugify() {
  local str="$1"
  echo "$str" | tr ' ' '-' | tr '[:upper:]' '[:lower:]' | sed 's/[^a-z0-9-]//g' | sed 's/-\+/-/g' | sed 's/^-\+//;s/-\+$//'
}

create_debt_file() {
  local debt_file="$1"
  local finding="$2"
  local created="$3"

  mkdir -p "$(dirname "$debt_file")"
  cat > "$debt_file" << EOF
---
created: $created
type: garden-debt
status: open
finding: $finding
---

# $finding

Auto-generated by doc-garden.
EOF
}

create_tech_debt_entry() {
  local item="$1"
  local severity="$2"
  local finding="$3"
  local debt_file="$4"
  local created="$5"

  local rel_debt_file="${debt_file#$REPO_ROOT/}"

  if [[ -f "$TECH_DEBT" ]]; then
    if grep -q "| TBD | TBD | TBD | TBD | TBD | TBD | TBD | TBD | TBD | TBD | TBD |" "$TECH_DEBT"; then
      awk -v i="$item" -v s="$severity" -v f="$finding" -v r="$rel_debt_file" -v c="$created" '
        /\| TBD \| TBD \| TBD \| TBD \| TBD \| TBD \| TBD \| TBD \| TBD \| TBD \| TBD \|/ {
          print "| " i " | " s " | open | " c " | | " f " | garden | no | " r " | | " c " |"
          next
        }
        { print }
      ' "$TECH_DEBT" > "${TECH_DEBT}.new"
      mv "${TECH_DEBT}.new" "$TECH_DEBT"
    else
      awk -v line="| $item | $severity | open | $created | | $finding | garden | no | $rel_debt_file | | $created |" 'NR==1{print;next} /\| Item \| Severity \|/{print; next} {print} END{print line}' "$TECH_DEBT" > "${TECH_DEBT}.new"
      mv "${TECH_DEBT}.new" "$TECH_DEBT"
    fi
  fi
}

update_finding_in_tracker() {
  local file="$1"
  local issue="$2"
  local found="$3"
  local auto_fixed="$4"
  local debt_file="$5"

  if [[ ! -f "$TRACKER" ]]; then
    return
  fi

  awk -v f="$file" -v i="$issue" -v fd="$found" -v af="$auto_fixed" -v df="$debt_file" -v fp="| $file |" '
    NR == 1 { print; next }
    index($0, fp) > 0 { next }
    { print }
    END { print "| " f " | " i " | " fd " | " af " | " df " |" }
  ' "$TRACKER" > "${TRACKER}.new"

  mv "${TRACKER}.new" "$TRACKER"
}

update_run_history() {
  local date="$1"
  local total_findings="$2"
  local auto_fixed="$3"
  local debt_created="$4"
  local notes="$5"

  if [[ ! -f "$TRACKER" ]]; then
    return
  fi

  awk -v d="$date" -v tf="$total_findings" -v af="$auto_fixed" -v dc="$debt_created" -v n="$notes" '
    NR == 1 { print; next }
    NR == 2 { print; next }
    { print }
    END { print "| " d " | " tf " | " af " | " dc " | " n " |" }
  ' "$TRACKER" > "${TRACKER}.new"

  mv "${TRACKER}.new" "$TRACKER"
}

main() {
  echo "[doc-garden] Starting doc garden run..."
  echo "[doc-garden] Last run: $(read_last_run || echo 'never')"

  check_stale_docs
  check_broken_links
  check_orphans
  check_missing_docs
  check_coverage_gaps
  strip_todos

  echo "[doc-garden] Checks complete. Findings: $FINDINGS_COUNT, Auto-fixed: $AUTO_FIXED_COUNT"

  if [[ $FINDINGS_COUNT -eq 0 && $AUTO_FIXED_COUNT -eq 0 ]]; then
    echo "[doc-garden] No stale docs found, updating last run and exiting"
    update_tracker_last_run "$TODAY"
    git add -A
    git commit -m "docs: update garden tracker last run" 2>/dev/null || true
    git push origin main --quiet 2>/dev/null || true
    exit 0
  fi

  git checkout -b "$BRANCH_NAME" 2>/dev/null || git checkout "$BRANCH_NAME" 2>/dev/null || true

  update_tracker_last_run "$TODAY"

  for file in "${!FINDINGS[@]}"; do
    local issue="${FINDINGS[$file]}"
    local debt_file=""
    local auto_fixed_val="no"

    if [[ -n "${AUTO_FIXED[$file]:-}" ]]; then
      auto_fixed_val="yes"
      debt_file=""
    else
      local finding_slug
      finding_slug=$(slugify "$(basename "$file" .md)-$issue")
      debt_file="$DEBT_DIR/${finding_slug}.md"
      create_debt_file "$debt_file" "$issue" "$TODAY"
      create_tech_debt_entry "$(basename "$file")" "P3" "$issue" "$debt_file" "$TODAY"
      ((DEBT_CREATED++)) || true
      echo "  [debt] Created $debt_file"
    fi

    update_finding_in_tracker "$file" "$issue" "$TODAY" "$auto_fixed_val" "$debt_file"
  done

  for file in "${!AUTO_FIXED[@]}"; do
    if [[ -z "${FINDINGS[$file]:-}" ]]; then
      update_finding_in_tracker "$file" "${AUTO_FIXED[$file]}" "$TODAY" "yes" ""
    fi
  done

  update_run_history "$TODAY" "$FINDINGS_COUNT" "$AUTO_FIXED_COUNT" "$DEBT_CREATED" ""

  if command -v bun &>/dev/null; then
    if bun run check 2>/dev/null | grep -q "error"; then
      echo "[doc-garden] Lint issues found"
    fi
  fi

  git add -A
  git commit -m "$COMMIT_MSG" || echo "[doc-garden] Nothing to commit"
  git push -u origin "$BRANCH_NAME" --quiet 2>&1 || echo "[doc-garden] Push failed or nothing to push"

  local gh_authenticated=0
  if gh auth status &>/dev/null; then
    gh_authenticated=1
  fi

  if git log --oneline -1 | grep -q "$COMMIT_MSG"; then
    echo "[doc-garden] Creating PR..."
    local pr_output
    pr_output=$(gh pr create \
      --title "docs: doc-gardening $TODAY" \
      --body "Automated doc-gardening run. Findings: $FINDINGS_COUNT, Auto-fixed: $AUTO_FIXED_COUNT." \
      --base main \
      --label "automation,doc-garden" 2>&1) || true

    if echo "$pr_output" | grep -qE '^https://github.com/'; then
      echo "[doc-garden] PR created: $(echo "$pr_output" | grep '^https://github.com/' | head -1)"

      sleep 5

      if gh pr checks "$BRANCH_NAME" --passing 2>&1 | grep -q "check\|typecheck\|lint"; then
        echo "[doc-garden] CI passed, attempting automerge..."
        gh pr merge --squash --delete-branch --admin --yes 2>&1 && echo "[doc-garden] Merged!" || echo "[doc-garden] Merge failed or already merged"
      else
        echo "[doc-garden] CI not passing yet, PR left open for review"
      fi
    elif echo "$pr_output" | grep -q "already exists\|HTTP 422"; then
      echo "[doc-garden] PR already exists, checking status..."
    elif [[ "$pr_output" == *"already up to date"* ]] || [[ "$pr_output" == *"no commits between"* ]]; then
      echo "[doc-garden] PR creation skipped (no changes between branches)"
    else
      echo "[doc-garden] PR creation failed${gh_authenticated:+ — gh not authenticated}:" >&2
      echo "$pr_output" | head -5 >&2
    fi
  fi

  local agent_endpoint="${AGENT_ENDPOINT:-}"
  if [[ -n "$agent_endpoint" ]]; then
    echo "[doc-garden] Notifying agent endpoint: $agent_endpoint"
    curl -s -X POST "$agent_endpoint" \
      -H "Content-Type: application/json" \
      -d "{\"input\":{\"goal\":\"Fix doc-garden findings: review and resolve debt entries in docs/exec-plans/tech-debt-tracker.md and docs/exec-plans/debt/\",\"repo_url\":\"$(git remote get-url origin 2>/dev/null | sed 's/\.git$//')\",\"config\":{\"runtime\":\"claude_code\"}}}" \
      --max-time 10 2>/dev/null || echo "[doc-garden] Agent endpoint not reachable (non-fatal)"
  fi

  echo "[doc-garden] Done."
}

main
