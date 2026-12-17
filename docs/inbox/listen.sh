#!/bin/sh
# Inbox listener (protocol §13). Usage, from NeoERP/: docs/inbox/listen.sh <inbox-stem>
#   e.g. docs/inbox/listen.sh erp-lead     docs/inbox/listen.sh accounts-lead-backend
# Local shell only: no tokens while waiting. It exits (and so wakes its session) when the inbox
# has something new. Run it in the background and start it again as the last action of every turn.
# - One listener per inbox: a new start stops the previous one for the same inbox.
# - Catch-up: on start it wakes at once if the inbox holds a message id with no line in the done
#   file, once per set of open ids (so a message that came while the session was busy is never lost,
#   even when the done file was written after it).
# - Pause: docs/inbox/.paused-all or docs/inbox/.paused-<stem>.
# - Status: docs/inbox/listen.sh --status  lists every inbox, its listener (live or not) and pauses.
set -u
stem=${1:?usage: listen.sh <inbox-stem> | --status}
cd "$(dirname "$0")/../.." || exit 1
if [ "$stem" = "--status" ]; then
  for i in docs/inbox/*.md; do
    case "$i" in *.done.md) continue;; esac
    s=$(basename "$i" .md); p=$(cat "docs/inbox/.listen-$s.pid" 2>/dev/null)
    if [ -n "$p" ] && ps -p "$p" -o command= 2>/dev/null | grep -q "listen.sh $s"; then st="listening"; else st="NOT listening"; fi
    [ -e "docs/inbox/.paused-$s" ] && st="$st, PAUSED"
    echo "$s: $st"
  done
  [ -e docs/inbox/.paused-all ] && echo "ALL PAUSED (.paused-all)"
  exit 0
fi
f="docs/inbox/$stem.md"; d="docs/inbox/$stem.done.md"
pidf="docs/inbox/.listen-$stem.pid"; seen="docs/inbox/.listen-$stem.seen"
[ -f "$f" ] || { echo "no inbox $f"; exit 1; }

mtime() { stat -f %m "$1" 2>/dev/null || stat -c %Y "$1"; }
paused() { [ -e docs/inbox/.paused-all ] || [ -e "docs/inbox/.paused-$stem" ]; }
mine() { [ "$(cat "$pidf" 2>/dev/null)" = "$$" ]; }

# Single instance: stop an older listener for this inbox (only if it really is a listener).
if [ -f "$pidf" ]; then
  old=$(cat "$pidf")
  if [ -n "$old" ] && [ "$old" != "$$" ] && ps -p "$old" -o command= 2>/dev/null | grep -q "listen.sh $stem"; then
    pkill -P "$old" 2>/dev/null; kill "$old" 2>/dev/null
  fi
fi
echo $$ > "$pidf"
# Record which Claude session owns this inbox, for the Stop-hook check (listen-check.sh).
c=$PPID
while [ -n "$c" ] && [ "$c" -gt 1 ]; do
  case "$(basename "$(ps -o comm= -p "$c" 2>/dev/null)")" in claude) echo "$stem" > "docs/inbox/.listen-owner-$c"; break;; esac
  c=$(ps -o ppid= -p "$c" 2>/dev/null | tr -d ' ')
done
trap 'mine && rm -f "$pidf"' EXIT
trap 'exit 0' INT TERM

# Ids in "## <date> · <ID> · From: …" headers that have no line in the done file.
# This Mac's own name ("old Mac" / "new Mac") from LISTEN_SELF or the untracked docs/inbox/.listen-self:
# headers "From: <self>" are our own posts and never count as open (L-015).
self=${LISTEN_SELF:-$(cat docs/inbox/.listen-self 2>/dev/null)}
open_ids() {
  grep "^## " "$f" | { if [ -n "$self" ]; then grep -v "From: $self"; else cat; fi; } | awk -F' · ' 'NF>2{print $2}' | while read -r id; do
    case "$id" in *[!A-Za-z0-9-]*|"") continue;; esac
    grep -qE "(^|[^A-Za-z0-9-])$id([^0-9]|$)" "$d" 2>/dev/null || echo "$id"
  done | tr '\n' ' '
}
report() {
  o=$(open_ids); echo "$1 in $f"; grep "^## " "$f" | tail -5
  [ -n "$o" ] && echo "Open (no done line): $o"
  printf '%s' "$o" > "$seen"; exit 0
}

while paused; do sleep 30; mine || exit 0; done

# Catch-up: open ids exist and this set was not reported already.
now=$(mtime "$f"); o=$(open_ids)
if [ -n "$o" ] && [ "$o" != "$(cat "$seen" 2>/dev/null)" ]; then
  report "UNHANDLED (arrived while not listening)"
fi

# Remote check (2026-12-09, two Macs on two accounts): every ~3 min fetch origin and wake when the inbox
# file on origin differs from the local one, so a message pushed by the other Mac wakes this session.
# The session pulls itself; this only fetches (no change to the working tree). LISTEN_REMOTE=0 turns it off.
branch=$(git rev-parse --abbrev-ref HEAD 2>/dev/null || echo master)
remote_changed() {
  [ "${LISTEN_REMOTE:-1}" = "1" ] || return 1
  git fetch -q origin "$branch" 2>/dev/null || return 1
  # Leads channel (L-492, 2026-12-17): also wake on any incoming commit named "L-<n>…", even when it missed leads.md.
  if [ "$stem" = "leads" ] && git log --format=%s "HEAD..origin/$branch" 2>/dev/null | grep -qE '^L-[0-9]+'; then return 0; fi
  [ "$(git rev-parse -q --verify "origin/$branch:$f" 2>/dev/null)" != "$(git hash-object "$f" 2>/dev/null)" ] || return 1
  # only when origin is ahead for this file (not our own unpushed edit)
  [ -n "$(git log -1 --format=%h "HEAD..origin/$branch" -- "$f" 2>/dev/null)" ]
}
m0=$now; tick=0
while :; do
  sleep 30
  mine || exit 0
  paused && continue
  tick=$((tick + 1))
  if [ $((tick % 6)) -eq 0 ] && remote_changed; then
    echo "NEW (pushed by the other Mac) in $f: git pull --rebase, then read"; git log -5 --format='  %h %s' "HEAD..origin/$branch"
    exit 0
  fi
  # The leads channel: a local change wakes only when it brings an open id from the other Mac
  # (our own pull can bring their post in before the remote check runs; own posts never count).
  if [ "$stem" = "leads" ]; then
    m=$(mtime "$f"); [ "$m" = "$m0" ] && continue
    m0=$m; o=$(open_ids)
    if [ -n "$o" ] && [ "$o" != "$(cat "$seen" 2>/dev/null)" ]; then report "NEW (pulled in locally)"; fi
    continue
  fi
  m=$(mtime "$f"); [ "$m" = "$m0" ] && continue
  while :; do sleep 90; m2=$(mtime "$f"); [ "$m2" = "$m" ] && break; m=$m2; done   # 90 s quiet: one wake per burst
  report "NEW"
done
