#!/usr/bin/env bats
# Tests for the foundation repo. Pure structure/contract checks — no network, no op,
# no bun. They guard the things that quietly break: a malformed manifest, an accidental
# secret commit, a syntax error in a critical script.

setup() {
  REPO="$(cd "$BATS_TEST_DIRNAME/.." && pwd)"
}

@test "manifest points at the Rig Keys 1Password vault" {
  grep -q 'op_vault: "Rig Keys"' "$REPO/keys/keys.manifest.yml"
}

@test "manifest declares at least one key" {
  count="$(grep -c '^  - name:' "$REPO/keys/keys.manifest.yml")"
  [ "$count" -ge 1 ]
}

@test "manifest carries NO secret values (packing list only)" {
  # if a real key value ever lands in the manifest, fail loudly
  run grep -nE 'sk-ant-|sbp_[A-Za-z0-9]|sb_secret|eyJ[A-Za-z0-9]' "$REPO/keys/keys.manifest.yml"
  [ "$status" -ne 0 ]
}

@test "every shell script is syntactically valid" {
  for f in install.sh loop-tick.sh keys/keys-sync keys/keys-doctor keys/loop/keys-loop-run; do
    bash -n "$REPO/$f"
  done
}

@test "the three DNA files exist" {
  [ -f "$REPO/CLAUDE.md" ]
  [ -f "$REPO/LOOP.md" ]
  [ -f "$REPO/LOG.md" ]
}

@test "the front door exists" {
  [ -f "$REPO/README.md" ]
  [ -f "$REPO/LICENSE" ]
  [ -f "$REPO/CHANGELOG.md" ]
  [ -f "$REPO/CONTRIBUTING.md" ]
}
