# Changelog

All notable changes to this project are documented here.
Format follows [Keep a Changelog](https://keepachangelog.com/en/1.1.0/);
this project adheres to [Semantic Versioning](https://semver.org/).

## [Unreleased]

## [0.1.0]

### Added
- Initial public release — the agentic-OS foundation installer.
- The three DNA files (`CLAUDE.md`, `LOOP.md`, `LOG.md`), the rooms, and an idempotent
  `install.sh` with a self-test.
- Self-healing key vault under `keys/` — one master store (1Password) every rig reads
  from; `keys-sync` delivers, `keys-doctor` verifies + auto-heals.
- CI: ShellCheck + `bash -n` + bats tests on every push.
- Front door: `README.md`, `LICENSE` (MIT), `CONTRIBUTING.md`.

[Unreleased]: https://github.com/craigfilek/fpm-agentic-os-5/compare/v0.1.0...HEAD
[0.1.0]: https://github.com/craigfilek/fpm-agentic-os-5/releases/tag/v0.1.0
