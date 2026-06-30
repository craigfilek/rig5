#!/usr/bin/env bash
# loop-tick.sh — ONE unattended lap of LOOP.md. The heartbeat: the smallest LMB.
#
# A trigger (the install, a launchd/cron timer, or a human) fires this with no hand on
# the wheel. It runs one lap of the loop:
#   read goal -> BUILD (the move) -> MEASURE (the smart number) -> LEARN (distill the
#   lesson) -> REVISE (current reality vs goal) -> LOG the 3-part entry + commit.
#
# BUILD now reads the work-OUT conductor: if there's an order in work/orders/, it runs
# the WORKER (a swappable plug — default `claude -p`) with work/CONTEXT.md + the order as
# the brief, then composts the order to archive/. Empty queue -> heartbeat (DNA check).
# The worker only fires if you opt in (set RIG_WORKER, or `touch .worker-enabled`), so a
# fresh install beats safely without ever calling out.
#
# KPI — the smart number: "loop ran successfully" = 1 (the goal). Failure = 0.
set -uo pipefail
RIG="$(cd "$(dirname "$0")" && pwd)"
cd "$RIG" || exit 1
TRIGGER="${LOOP_TRIGGER:-manual}"
TS="$(date '+%F %T')"
GOAL=1

# --- BUILD (the move) — top work order -> worker, else heartbeat -------------------
ORDERS="$RIG/work/orders"
TOP="$(ls "$ORDERS"/*.md 2>/dev/null | sort | head -1)"
MOVE_OK=1
MOVE_DESC="heartbeat (no open orders) — DNA intact, lap ran clean"
if [ -n "$TOP" ] && [ -f "$TOP" ]; then
  ORDER="$(basename "$TOP")"
  if [ -n "${RIG_WORKER:-}" ] || [ -f "$RIG/.worker-enabled" ]; then
    WORKER="${RIG_WORKER:-claude -p}"
    # shellcheck disable=SC2086  # $WORKER is a command+args (e.g. "claude -p") — split on purpose
    if cat "$RIG/work/CONTEXT.md" "$TOP" 2>/dev/null \
         | timeout "${WORKER_TIMEOUT:-600}" $WORKER > "$RIG/work/.last-lap.out" 2>"$RIG/work/.last-lap.err"; then
      mkdir -p "$RIG/archive"
      mv "$TOP" "$RIG/archive/$ORDER" 2>/dev/null
      MOVE_OK=1; MOVE_DESC="built order '$ORDER' via worker -> composted to archive/"
    else
      MOVE_OK=0; MOVE_DESC="worker failed on order '$ORDER' (see work/.last-lap.err)"
    fi
  else
    MOVE_OK=1; MOVE_DESC="order '$ORDER' pending — worker disabled (set RIG_WORKER or touch .worker-enabled)"
  fi
else
  for f in CLAUDE.md LOOP.md LOG.md; do [ -s "$RIG/$f" ] || MOVE_OK=0; done
fi

# --- MEASURE (the smart number) — 1 = loop ran successfully, 0 = it did not -------
SMART=$MOVE_OK

# --- count the beat ---------------------------------------------------------------
LASTBEAT="$(cat "$RIG/.loop-state" 2>/dev/null || echo 0)"
BEAT=$(( LASTBEAT + 1 )); echo "$BEAT" > "$RIG/.loop-state"

# --- LEARN + REVISE (current reality vs goal) -------------------------------------
if [ "$SMART" -eq "$GOAL" ]; then
  REALITY="$MOVE_DESC. On goal."
else
  REALITY="$MOVE_DESC. Off goal — needs a hand."
fi

# --- LOG (the 3-part entry + the smart number) + commit ---------------------------
cat >> "$RIG/LOG.md" <<EOF

## $TS — lap #$BEAT [$TRIGGER]
- a. What happened: the loop fired ($TRIGGER) and ran one lap — $MOVE_DESC.
- b. Lesson: the heartbeat runs end-to-end on its own (read goal -> move -> measure -> log -> commit).
- c. Reality vs goal: $REALITY  ·  smart number: $SMART / goal $GOAL
EOF
git add -- LOG.md .loop-state archive >/dev/null 2>&1
git commit -q -m "lap #$BEAT [$TRIGGER] — smart number $SMART/$GOAL, self-logged" >/dev/null 2>&1
echo "tick [$TRIGGER]: lap #$BEAT — smart number $SMART / goal $GOAL"
[ "$SMART" -eq "$GOAL" ]
