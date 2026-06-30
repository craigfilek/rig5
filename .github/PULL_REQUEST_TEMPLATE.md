## What + why

<!-- One paragraph: what this changes and why. Link any related issue. -->

## Checklist

- [ ] Branched for the task (never committed straight to `master`)
- [ ] [Conventional Commit](https://www.conventionalcommits.org/) message (`type: summary`)
- [ ] `shellcheck` clean and `bats tests/` pass (CI confirms on push)
- [ ] **No secret values added** — only the packing list (`keys/keys.manifest.yml`); real values live in 1Password
- [ ] Reversible + minimal — the repo didn't get heavier
