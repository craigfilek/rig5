#!/usr/bin/env bash
set -uo pipefail
# install.sh — Autopoietic Agentic OS · STAGE 1: THE FOUNDATION
#
# Stands up a Rig-5-shaped instance: the 3 DNA files (CLAUDE/LOG/LOOP) + the JVC rooms +
# an ISOLATED brain + the seven foundation tools (Claude · GitHub · Supabase · Vercel ·
# Obsidian · Ollama · Hermes). Then it SELF-TESTS its own output (match-start check).
#
# Philosophy (owner's law): own your context, no vendor lock-in. The durable layer (this repo +
# the folders + crons-as-files) is OURS; the brain (LLM) and the window (UI) are swappable plugs.
#
# Honesty rule: scriptable steps run. Steps that need YOUR account/login or are outward-facing
# (create a public repo, link a paid project) are DETECTED and GUIDED, never faked. They print a
# "TODO" line and get marked in STATUS. Nothing claims done that isn't.
#
# Idempotent: every step checks "already done?" first. Re-run safely.
# Match-start: a fresh clone → ./install.sh <dir> → prints PASS and exits 0.
#
# Usage:  ./install.sh [INSTANCE_DIR]      (default: ~/rig-5)
#         BRAIN_NAME=rig-5 ./install.sh

INSTANCE="${1:-$HOME/rig-5}"
BRAIN_NAME="${BRAIN_NAME:-$(basename "$INSTANCE")}"
KIT="$(cd "$(dirname "$0")" && pwd)"
GBRAIN="${GBRAIN:-$HOME/.bun/bin/gbrain}"
# ISOLATED brain home — the hard requirement. The rig gets its OWN brain, NOT the global ~/.gbrain,
# so prior builds cannot leak in via federated recall. gbrain stores the brain at $GBRAIN_HOME/.gbrain,
# so GBRAIN_HOME is the rig ROOT (setting it to <rig>/.gbrain double-nests to .gbrain/.gbrain).
export GBRAIN_HOME="$INSTANCE"
BRAIN_DIR="$INSTANCE/.gbrain"

STATUS="$INSTANCE/STATUS.md"
say()  { printf "\n\033[1m== %s\033[0m\n" "$1"; }
ok()   { printf "  \033[32m✓\033[0m %s\n" "$1"; }
todo() { printf "  \033[33m▸ TODO\033[0m %s\n" "$1"; }
tbd()  { printf "  \033[36m… TBD\033[0m  %s\n" "$1"; }
row()  { printf "| %s | %s | %s |\n" "$1" "$2" "$3" >> "$STATUS"; }

# ── 0. prereqs (the only hard deps) ───────────────────────────────────────────
say "prereqs (git · bun · node)"
command -v git  >/dev/null || { echo "  ! git required — https://git-scm.com"; exit 1; }
command -v bun  >/dev/null || { echo "  ! bun required — https://bun.sh/install"; exit 1; }
command -v node >/dev/null || { echo "  ! node required — https://nodejs.org"; exit 1; }
ok "git $(git --version | awk '{print $3}') · bun $(bun --version) · node $(node --version)"

# ── 1. DNA + cells FIRST (the Map leads; structure before content) ────────────
say "JVC scaffold → $INSTANCE"
# The rig is CELLS, not filing cabinets. Each cell is a folder that's alive (DNA rule 1: Birth).
# Knowledge is NOT a separate bucket — each cell logs its own, and gbrain recalls across all of them.
mkdir -p "$INSTANCE"/{life,ventures,content,archive,work/orders}
# the DNA files, stamped from the kit (brain name substituted into the Map)
[ -f "$INSTANCE/CLAUDE.md" ] || sed "s#__BRAIN_NAME__#$BRAIN_NAME#g" "$KIT/CLAUDE.md" > "$INSTANCE/CLAUDE.md"
[ -f "$INSTANCE/LOOP.md" ]   || cp "$KIT/LOOP.md" "$INSTANCE/LOOP.md"
[ -f "$INSTANCE/LOG.md" ]    || cp "$KIT/LOG.md"  "$INSTANCE/LOG.md"
[ -f "$INSTANCE/LICENSE.md" ] || cp "$KIT/LICENSE.md" "$INSTANCE/LICENSE.md"   # the DNA (5 rules)
# the North Star — the CEO interview fills it; every cell ladders here
[ -f "$INSTANCE/GOAL.md" ] || printf '# GOAL.md — the North Star (the top of the rig)\n\n> The CEO interview fills this in your words. Every cell ladders UP to it.\n\n## The North Star\nIdeas → cashflow → fund Purpose.ai → 100MM men with purpose.\n\n## Scoreboard (pass/fail — we only ever work `[ ]` lines)\n- [ ] (filled by the CEO interview — run `ceo-interview.md`)\n' > "$INSTANCE/GOAL.md"
# the heartbeat — the smallest LMB; install is its first trigger
cp "$KIT/loop-tick.sh" "$INSTANCE/loop-tick.sh"; chmod +x "$INSTANCE/loop-tick.sh"
[ -f "$INSTANCE/.loop-state" ] || echo 0 > "$INSTANCE/.loop-state"
# every cell is BORN with its DNA — GOAL (where it's going) + LOG (its memory). DNA rule 1: Birth.
for cell in life ventures content; do
  [ -f "$INSTANCE/$cell/GOAL.md" ] || printf '# GOAL.md — %s/ (a cell of this rig)\n\n## Ladders up to\nThe North Star (root `GOAL.md`). State how THIS cell moves a line toward cashflow.\n\n## This cell'\''s goal\n(one sentence — the job this cell exists to do)\n\n## Scoreboard\n- [ ] (a pass/fail line)\n' "$cell" > "$INSTANCE/$cell/GOAL.md"
  [ -f "$INSTANCE/$cell/LOG.md" ]  || printf '# LOG.md — %s/\n\nOne entry per lap: what happened · the lesson · current reality vs the goal. Append-only.\n' "$cell" > "$INSTANCE/$cell/LOG.md"
done
[ -f "$INSTANCE/archive/CONTEXT.md" ] || printf '# archive/ — the compost room\n\nRetired cells land here, never deleted (DNA rule 4: Compost). Mined for signal.\n' > "$INSTANCE/archive/CONTEXT.md"
# work/orders/ — the engine's move-queue (loop-tick reads it); machine plumbing, not a knowledge cabinet
[ -f "$INSTANCE/work/CONTEXT.md" ]    || cp "$KIT/work/CONTEXT.md" "$INSTANCE/work/CONTEXT.md"
[ -e "$INSTANCE/work/orders/.keep" ]  || : > "$INSTANCE/work/orders/.keep"
[ -d "$INSTANCE/.git" ]                || ( cd "$INSTANCE" && git init -q )
ok "DNA: CLAUDE · GOAL · LOOP · LOG · cells: life · ventures · content · archive"

# fresh STATUS each run
{ echo "# STATUS — Rig 5 foundation (Stage 1)"; echo; echo "Generated by install.sh on $(date '+%F %T')."; echo;
  echo "| Tool | Status | Next |"; echo "|------|--------|------|"; } > "$STATUS"

# ── 2. ISOLATED BRAIN (hard requirement) ──────────────────────────────────────
say "isolated brain → $BRAIN_DIR (this rig's OWN brain, not global ~/.gbrain)"
mkdir -p "$BRAIN_DIR"

# Embeddings: prefer LOCAL Ollama (semantic search, $0, NO API key). Fall back to
# keyword-only if Ollama isn't around. Cloud keys (OpenAI/ZeroEntropy) are an optional
# upgrade, never required — own your context, no vendor lock-in.
# NOTE (hard-won): dims must match the model, and you CANNOT switch embedding dims on an
# existing Postgres schema — they're baked in at first init.
EMB=(--no-embedding); EMB_DESC="keyword recall (no local embedder)"
if command -v ollama >/dev/null 2>&1 && ollama list 2>/dev/null | grep -qi 'nomic-embed-text'; then
  EMB=(--embedding-model ollama:nomic-embed-text --embedding-dimensions 768); EMB_DESC="semantic via local Ollama (no key)"
elif command -v ollama >/dev/null 2>&1; then
  printf "  pulling nomic-embed-text for free local semantic search (~274MB, one-time)…\n"
  if ollama pull nomic-embed-text >/dev/null 2>&1; then
    EMB=(--embedding-model ollama:nomic-embed-text --embedding-dimensions 768); EMB_DESC="semantic via local Ollama (pulled nomic-embed-text)"
  fi
fi

if ! "$GBRAIN" --version >/dev/null 2>&1; then
  todo "gbrain not installed — bun install -g github:garrytan/gbrain, then re-run"
  row "Isolated brain" "install" "bun install -g github:garrytan/gbrain + re-run"
elif "$GBRAIN" config get engine >/dev/null 2>&1; then
  ok "brain already initialized ($("$GBRAIN" config get engine 2>/dev/null) engine) — leaving as-is (idempotent)"
  row "Isolated brain" "ready" "—"
elif [ -n "${GBRAIN_DATABASE_URL:-}" ]; then
  # durable engine: Supabase Postgres. Connect as the `postgres` role via its SESSION POOLER
  # URL (custom roles can't run the event-trigger migration). URL via env, never argv.
  # --non-interactive is REQUIRED or gbrain silently falls back to local PGLite.
  if GBRAIN_DATABASE_URL="$GBRAIN_DATABASE_URL" "$GBRAIN" init --non-interactive "${EMB[@]}" --json >/dev/null 2>&1; then
    ok "brain on Supabase Postgres (durable) · $EMB_DESC — isolated at $BRAIN_DIR"
    row "Isolated brain" "ready (supabase · ${EMB_DESC%% *})" "—"
  else
    todo "Supabase init failed — use the postgres SESSION POOLER URL (Settings → Database → Connection Pooler → Session). Falling back to local PGLite."
    "$GBRAIN" init --non-interactive --pglite "${EMB[@]}" --json >/dev/null 2>&1 && ok "brain on PGLite (local fallback) · $EMB_DESC"
    row "Isolated brain" "pglite (fallback)" "set GBRAIN_DATABASE_URL=<postgres Session Pooler URL> + re-run for durable"
  fi
else
  # zero-account default: local PGLite + local Ollama embeddings = semantic, durable-enough, $0.
  if "$GBRAIN" init --non-interactive --pglite "${EMB[@]}" --json >/dev/null 2>&1; then
    ok "brain on PGLite (local, zero-account) · $EMB_DESC — isolated at $BRAIN_DIR"
    row "Isolated brain" "ready (pglite · ${EMB_DESC%% *})" "durable: set GBRAIN_DATABASE_URL=<postgres Session Pooler URL> + re-run"
  else
    todo "gbrain init failed — run: GBRAIN_HOME=$GBRAIN_HOME $GBRAIN init --non-interactive --pglite ${EMB[*]}"
    row "Isolated brain" "init failed" "GBRAIN_HOME=$GBRAIN_HOME gbrain init --non-interactive --pglite"
  fi
fi
echo "  isolation GUARANTEED by GBRAIN_HOME=$GBRAIN_HOME → brain at $BRAIN_DIR; recall sees only THIS rig."

# ── 3..9 the seven foundation tools ───────────────────────────────────────────
say "foundation tools"

# Claude — frontier brain + build bench
if command -v claude >/dev/null; then ok "Claude — $(command -v claude)"; row "Claude" "ready" "—"
else todo "Claude Code not found — https://claude.com/claude-code"; row "Claude" "install" "install Claude Code"; fi

# GitHub — code + track record
if command -v gh >/dev/null && gh auth status >/dev/null 2>&1; then
  ok "GitHub — authed as $(gh api user -q .login 2>/dev/null || echo '?')"
  todo "create a PRIVATE repo + push (outward-facing → needs your 'go')"
  row "GitHub" "authed" "create private repo + push (your go)"
else
  todo "GitHub — install gh + 'gh auth login'"; row "GitHub" "auth" "gh auth login"
fi

# Supabase — the database (also the brain's durable engine)
if command -v supabase >/dev/null; then
  ok "Supabase CLI — $(supabase --version 2>/dev/null | head -1)"
  todo "create/link a Rig-5 project (needs your 'go') — this also becomes the brain's engine"
  row "Supabase" "CLI ready" "create/link Rig-5 project (your go)"
else
  todo "Supabase — brew install supabase/tap/supabase"; row "Supabase" "install" "install Supabase CLI"
fi

# Vercel — hosting the face (blog, dashboards)
if command -v vercel >/dev/null; then
  ok "Vercel CLI — $(vercel --version 2>/dev/null)"; todo "link a project for the face (your go)"; row "Vercel" "CLI ready" "link project (your go)"
else
  todo "Vercel — npm i -g vercel, then 'vercel login'"; row "Vercel" "install" "install + login Vercel"
fi

# Obsidian — the ocean floor (durable knowledge); wire memory/ to the vault
VAULT="${OBSIDIAN_VAULT:-$HOME/Obsidian Vault}"
if [ -d "$VAULT" ]; then
  ok "Obsidian vault — $VAULT"
  [ -e "$INSTANCE/vault" ] || ln -s "$VAULT" "$INSTANCE/vault"
  ok "wired vault/ → the ocean floor (durable knowledge; gbrain indexes it)"
  row "Obsidian" "wired" "vault/ → $VAULT"
else
  todo "Obsidian vault not found at $VAULT — set OBSIDIAN_VAULT and re-run"; row "Obsidian" "locate" "set OBSIDIAN_VAULT"
fi

# Ollama — local / cheap / private brains
if command -v ollama >/dev/null && ollama list >/dev/null 2>&1; then
  ok "Ollama — running ($(ollama list 2>/dev/null | awk 'NR>1{print $1}' | tr '\n' ' '))"
  row "Ollama" "ready" "—"
else
  todo "Ollama — https://ollama.com (then 'ollama pull qwen3:14b')"; row "Ollama" "install" "install + pull qwen3:14b"
fi

# Hermes — the runtime (worker + triggers + channels)
if [ -d "$HOME/hermes-agent" ]; then
  ok "Hermes — $HOME/hermes-agent"
  todo "point Hermes at $INSTANCE + wire the first cron (its 'job' against the folders)"
  row "Hermes" "present" "point at $INSTANCE + first cron"
else
  todo "Hermes not found at ~/hermes-agent"; row "Hermes" "install" "install Hermes runtime"
fi

# ── 9.6 KEYS VAULT (one master keys store every rig reads from) ───────────────
# The packing list (keys/keys.manifest.yml) + the delivery truck (keys-sync) + the
# smoke alarm (keys-doctor). 1Password is the master of record; values never touch git.
# Idempotent: symlink the two tools onto PATH, then let keys-doctor verify (it degrades
# to a friendly AMBER toggle message if 1Password CLI isn't signed in yet — never crashes).
say "keys vault (1Password → every destination)"
if [ -d "$KIT/keys" ]; then
  mkdir -p "$HOME/.local/bin"
  ln -sf "$KIT/keys/keys-sync"   "$HOME/.local/bin/keys-sync"
  ln -sf "$KIT/keys/keys-doctor" "$HOME/.local/bin/keys-doctor"
  ok "keys-sync · keys-doctor → ~/.local/bin (run 'keys-doctor' to verify keys anytime)"
  row "Keys vault" "wired" "flip 1Password: Settings → Developer → Integrate with 1Password CLI"
  # --- self-healing loop: a launchd LaunchAgent runs keys-doctor on a schedule + at login.
  # It runs LOCALLY (where 1Password + Touch ID live), auto-heals drift, and pings Craig
  # ONCE only on a true RED. Install is idempotent + never errors if launchctl is missing.
  if [ -f "$KIT/keys/loop/com.rig.keys-doctor.plist" ] && command -v launchctl >/dev/null 2>&1; then
    LA_DIR="$HOME/Library/LaunchAgents"
    LA_PLIST="$LA_DIR/com.rig.keys-doctor.plist"
    RUNNER="$KIT/keys/loop/keys-loop-run"
    chmod +x "$RUNNER" 2>/dev/null || true
    mkdir -p "$LA_DIR"
    # stamp the absolute runner path into the installed plist (template → installed copy)
    sed "s#__RUNNER__#$RUNNER#g" "$KIT/keys/loop/com.rig.keys-doctor.plist" > "$LA_PLIST"
    if plutil -lint "$LA_PLIST" >/dev/null 2>&1; then
      # reload cleanly: boot out an old copy if present, then bootstrap fresh (idempotent).
      launchctl bootout "gui/$(id -u)/com.rig.keys-doctor" >/dev/null 2>&1 || true
      if launchctl bootstrap "gui/$(id -u)" "$LA_PLIST" >/dev/null 2>&1; then
        ok "self-healing loop installed — keys-doctor runs at login + every 4h (logs → ~/Library/Logs/rig-keys-doctor.log)"
        row "Keys loop" "running" "auto-heals drift; pings only on a true RED"
      else
        todo "launchd loop not loaded (run manually: launchctl bootstrap gui/$(id -u) $LA_PLIST)"
        row "Keys loop" "not loaded" "launchctl bootstrap gui/$(id -u) $LA_PLIST"
      fi
    else
      todo "keys loop plist failed plutil lint — not loaded"
      row "Keys loop" "bad plist" "check keys/loop/com.rig.keys-doctor.plist"
    fi
  else
    tbd "self-healing loop skipped (no launchctl, or plist missing) — keys-doctor still runs at boot"
  fi
  # verify once; keys-doctor exits 0 on green OR amber-by-design, non-zero only on a real RED gap
  bash "$KIT/keys/keys-doctor" || todo "keys-doctor found a RED gap — see its output (paste the named key into the 'Rig Keys' 1Password vault)"
else
  todo "keys/ folder not found in the kit — keys vault not wired"
  row "Keys vault" "missing" "restore keys/ in the installer repo"
fi

# ── 9.5 FIRST BEAT (install is the first trigger — the heart beats once) ──────
say "first beat (the heartbeat's first lap)"
( cd "$INSTANCE" && LOOP_TRIGGER=install bash loop-tick.sh ) || true

# ── 10. SELF-TEST (match-start check — folded in from the old TEST.md) ─────────
say "self-test (match-start)"
fail=0
for f in CLAUDE.md GOAL.md LOOP.md LOG.md LICENSE.md loop-tick.sh life/GOAL.md life/LOG.md; do
  [ -s "$INSTANCE/$f" ] || { echo "  ✗ MISSING/empty: $f"; fail=1; }
done
grep -q "smart number: 1 / goal 1" "$INSTANCE/LOG.md" 2>/dev/null || { echo "  ✗ no successful beat logged (smart number 1)"; fail=1; }
for d in life ventures content archive work work/orders .gbrain; do
  [ -d "$INSTANCE/$d" ] || { echo "  ✗ MISSING dir: $d/"; fail=1; }
done
grep -q "JVC is the law" "$INSTANCE/CLAUDE.md" 2>/dev/null || { echo "  ✗ CLAUDE.md missing 'JVC is the law'"; fail=1; }
grep -q "| Task" "$INSTANCE/CLAUDE.md" 2>/dev/null         || { echo "  ✗ CLAUDE.md missing routing table"; fail=1; }
[ -f "$STATUS" ]                                            || { echo "  ✗ STATUS.md not written"; fail=1; }

say "Stage 1 — read $STATUS"
echo "  green = ready · TODO = your move (often a login/'go') · TBD = a research pass is finalizing it"
if [ -f "$KIT/ceo-interview.md" ]; then
  [ -f "$INSTANCE/ceo-interview.md" ] || cp "$KIT/ceo-interview.md" "$INSTANCE/ceo-interview.md"
  echo "  next → make this rig YOURS: run the CEO interview ($INSTANCE/ceo-interview.md, or the /onboard skill)."
  echo "        it fills GOAL.md + the cells in your words — or point it at your private soul repo to hydrate at once."
fi
if [ "$fail" -eq 0 ]; then
  printf "\n\033[32mPASS — Stage 1 foundation green (match-start)\033[0m\n"
else
  printf "\n\033[31mFAIL — match-start check did not pass (see ✗ above)\033[0m\n"
fi
exit "$fail"
