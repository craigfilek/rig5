#!/usr/bin/env bash
# checker.sh — proves the LIVE GitHub copy of this repo is safe to clone and trust.
# Clones fresh from GitHub (never the local checkout), then checks all four of
# GOAL.md scoreboard item 11's requirements: setup works, license is open,
# no secrets leaked, and this is a re-runnable proof — not a one-time claim.
set -uo pipefail

REPO_URL="https://github.com/craigfilek/fpm-agentic-os-5.git"
WORKDIR="$(mktemp -d "${TMPDIR:-/tmp}/rig5-checker.XXXXXX")"
CLONE_DIR="$WORKDIR/repo"
INSTALL_TARGET="$WORKDIR/install-test"
FAIL=0

cleanup() { rm -rf "$WORKDIR"; }
trap cleanup EXIT

pass() { printf '  \033[32m✓\033[0m %s\n' "$1"; }
fail() { printf '  \033[31m✗\033[0m %s\n' "$1"; FAIL=1; }

echo "== cloning the LIVE GitHub copy (not local files) =="
if git clone --quiet "$REPO_URL" "$CLONE_DIR" 2>/dev/null; then
  pass "cloned $REPO_URL"
else
  fail "could not clone $REPO_URL"
  exit 1
fi
cd "$CLONE_DIR" || exit 1

echo "== license is open =="
if [ -f LICENSE ] && grep -qi "MIT License" LICENSE; then
  pass "LICENSE present and MIT"
else
  fail "no MIT LICENSE file found at repo root"
fi

echo "== no secrets leaked =="
SECRET_PATTERN='sk-[a-zA-Z0-9]{20,}|AKIA[0-9A-Z]{16}|ghp_[a-zA-Z0-9]{30,}|xox[baprs]-[0-9a-zA-Z-]{10,}|-----BEGIN (RSA |EC |OPENSSH )?PRIVATE KEY-----|api[_-]?key[\"'"'"' ]*[:=][\"'"'"' ]*[a-zA-Z0-9]{16,}|password[\"'"'"' ]*[:=][\"'"'"' ]*[^\"'"'"' ]{6,}'
if git grep -InE "$SECRET_PATTERN" -- . >/tmp/rig5-checker-secrets.$$ 2>/dev/null; then
  fail "secret-shaped string found — see /tmp/rig5-checker-secrets.$$"
else
  rm -f /tmp/rig5-checker-secrets.$$
  pass "no secret-shaped strings in tracked files"
fi
if grep -qE '^\*?\.env|^keys\.env|^\*\.secret' .gitignore 2>/dev/null; then
  pass ".gitignore covers .env / keys.env / *.secret"
else
  fail ".gitignore does not cover common secret-file patterns"
fi

echo "== setup steps work (fresh install, exit code + PASS line) =="
if OUT=$(./install.sh "$INSTALL_TARGET" 2>&1) && echo "$OUT" | grep -q "PASS — Stage 1 foundation green"; then
  pass "install.sh exited 0 and printed the match-start PASS line"
else
  fail "install.sh did not complete cleanly — see output below"
  echo "$OUT" | tail -20
fi

echo
if [ "$FAIL" -eq 0 ]; then
  echo "PASS — live GitHub copy of fpm-agentic-os-5 clones, installs, and is clean."
  exit 0
else
  echo "FAIL — one or more checks above failed on the live GitHub copy."
  exit 1
fi
