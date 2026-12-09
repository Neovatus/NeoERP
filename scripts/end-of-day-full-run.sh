#!/bin/bash
# End-of-day full run on develop (D-135 J-5; docs/process/workflow.md §4). Old Mac, run by the lead or a scheduler,
# no agent. This run and the pre-promotion run need no ask; any other whole-suite run still needs Jabran's yes.
#
# For each repo (App first, then BackEnd, one at a time) with new commits on origin/develop since its last recorded
# run, it makes a clean detached worktree of origin/develop under NeoERP-worktrees/eod-<repo>, runs that repo's own
# whole-suite command there, appends one result line to docs/process/eod-runs.md and removes the worktree.
# Exit 0 when every run passed or was skipped; 1 when any run was red; 2 on a usage or setup error.
#
# Whole-suite commands (from each repo's scripts/verify.sh and docs/operations/verify.md; builder form, no marker):
#   App:     scripts/verify.sh --scoped-tests-only --full
#   BackEnd: scripts/verify.sh --scoped-tests-only     (on a range not based on a phase/<N> tip it runs the whole
#                                                       suite; BackEnd refuses --full with --scoped-tests-only)
# Each verify.sh takes its own repo's Gradle lock and Gradle home and stops its daemons at the end. BackEnd needs
# Docker up (Testcontainers skips fail the run).
#
# Network: git fetch only. Reads no .env or secret file.
#
# Usage: scripts/end-of-day-full-run.sh [--dry-run] [--force]
#   --dry-run  say what would run, run nothing, write nothing
#   --force    run even when origin/develop has not moved since the last recorded run
set -u

dry_run=0; force=0
for a in "$@"; do
  case "$a" in
    --dry-run) dry_run=1 ;;
    --force) force=1 ;;
    *) echo "usage: $0 [--dry-run] [--force]" >&2; exit 2 ;;
  esac
done

ws="$(cd "$(dirname "$0")/.." && pwd)"
wt_root="${NEOERP_WORKTREES:-$(dirname "$ws")/NeoERP-worktrees}"
log_file="$ws/docs/process/eod-runs.md"
log_dir="${EOD_LOG_DIR:-/private/tmp/neoerp-eod}"

# name | checkout dir | whole-suite command (run inside the worktree)
repos=(
  "app|$ws/NeoERP-App|scripts/verify.sh --scoped-tests-only --full"
  "be|$ws/NeoERP-BackEnd|scripts/verify.sh --scoped-tests-only"
)

if [[ ! -f "$log_file" ]]; then
  if [[ "$dry_run" -eq 0 ]]; then
    cat > "$log_file" <<'EOF'
# End-of-day full runs on develop

Written by `scripts/end-of-day-full-run.sh` (D-135 J-5). One line per run. A red becomes an escaped-defect row in
`docs/process/escaped-defects.md` for the origin flow's lead.

| date (local) | repo | develop sha | result | minutes | log |
|---|---|---|---|---|---|
EOF
  fi
fi

last_sha() { # last recorded sha for a repo, or empty
  [[ -f "$log_file" ]] || return 0
  awk -F'|' -v r=" $1 " '$3 == r { s = $4 } END { gsub(/ /, "", s); print s }' "$log_file"
}

record() { # repo sha result minutes log
  local line
  line="| $(date '+%Y-%m-%d %H:%M') | $1 | $2 | $3 | $4 | $5 |"
  echo "eod: $line"
  [[ "$dry_run" -eq 1 ]] || echo "$line" >> "$log_file"
}

red=0
mkdir -p "$log_dir" "$wt_root" || exit 2

for entry in "${repos[@]}"; do
  IFS='|' read -r name dir cmd <<< "$entry"
  if [[ ! -d "$dir/.git" && ! -f "$dir/.git" ]]; then
    echo "eod: $name: no checkout at $dir" >&2; red=1; continue
  fi
  if ! git -C "$dir" fetch --quiet origin develop; then
    echo "eod: $name: git fetch failed" >&2; record "$name" "-" "ERROR (fetch)" 0 "-"; red=1; continue
  fi
  sha="$(git -C "$dir" rev-parse --short=12 origin/develop)" || { red=1; continue; }
  prev="$(last_sha "$name")"
  if [[ "$force" -eq 0 && -n "$prev" && "$prev" == "$sha" ]]; then
    echo "eod: $name: origin/develop $sha already run, skipped"
    continue
  fi

  wt="$wt_root/eod-$name"
  log="$log_dir/eod-$name-$sha-$(date +%Y%m%d-%H%M).log"
  echo "eod: $name: origin/develop $sha (last run: ${prev:-none}) -> $cmd in $wt"
  if [[ "$dry_run" -eq 1 ]]; then continue; fi

  # A clean worktree every time: remove a leftover one first.
  if [[ -e "$wt" ]]; then
    git -C "$dir" worktree remove --force "$wt" 2>/dev/null || rm -rf "$wt"
    git -C "$dir" worktree prune
  fi
  if ! git -C "$dir" worktree add --quiet --detach "$wt" origin/develop; then
    echo "eod: $name: worktree add failed" >&2; record "$name" "$sha" "ERROR (worktree)" 0 "-"; red=1; continue
  fi

  start=$(date +%s)
  ( cd "$wt" && $cmd ) > "$log" 2>&1
  rc=$?
  minutes=$(( ( $(date +%s) - start + 59 ) / 60 ))
  if [[ "$rc" -eq 0 ]]; then
    record "$name" "$sha" "PASS" "$minutes" "$log"
  else
    record "$name" "$sha" "RED (exit $rc): $(tail -n 1 "$log" | tr '|' '/' | cut -c1-120)" "$minutes" "$log"
    red=1
  fi

  git -C "$dir" worktree remove --force "$wt" 2>/dev/null || rm -rf "$wt"
  git -C "$dir" worktree prune
done

exit "$red"
