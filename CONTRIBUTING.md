# Contributing

This is a foundation repo — small on purpose. The bar for any change: it keeps the rig
**minimal, reversible, and honest**. If a change makes the repo feel heavier, it's wrong.

## The flow

1. **Branch** — never commit straight to `master`. Name the branch for the task
   (`fix/...`, `feat/...`, `refactor/...`, `chore/...`).
2. **Commit** in [Conventional Commits](https://www.conventionalcommits.org/) style:
   `type: short summary` (e.g. `fix: keys-sync stdin delivery`).
3. **Open a PR** with a one-paragraph "what + why". The owner reviews and merges —
   the rig never merges its own.
4. **Keep it green** — `shellcheck` clean, and `install.sh` still self-tests to PASS.

## The laws (non-negotiable)

- **Secrets never touch git.** Values live only in the 1Password `Rig Keys` vault. This
  repo carries the *packing list*, never a key. See [`keys/README.md`](keys/README.md).
- **Reversible by default.** Copy don't move; archive, never delete; version everything.
- **Honest output.** Scriptable steps run; steps needing a human login are detected and
  guided, never faked. Nothing claims "done" that isn't.
- **One idea per file.** The filename is the index — no database needed.

## Running it locally

```bash
./install.sh ~/some-test-rig     # idempotent; safe to re-run
./keys/keys-doctor               # verify the key vault is whole
shellcheck install.sh loop-tick.sh keys/keys-sync keys/keys-doctor
```
