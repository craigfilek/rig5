# Rig 5 — the agentic-OS foundation

> One repo URL → a working "second brain that runs like a company." Point a fresh
> machine at the installer, answer a few questions, and you have an isolated brain +
> a self-running loop + a self-healing key vault. Green lamp = a working rig.

This is **Stage 1: the foundation** — storage, memory, an isolated brain, and the
wiring of the core tools, so agentic loops can run like a McDonald's for knowledge
work. Everything else (SIFT, the departments) layers on top later.

---

## Quick start

```bash
git clone https://github.com/craigfilek/fpm-agentic-os-5.git
cd fpm-agentic-os-5
./install.sh ~/.claude        # installs flat into the Claude home (default)
```

The installer is **idempotent** — safe to re-run. It scaffolds the rooms, stamps the
three DNA files, stands up an isolated brain, and self-tests. Scriptable steps run;
steps that need your login are detected and guided, never faked.

**Prereqs:** `git`, [`bun`](https://bun.sh/install), `node`.

---

## The whole repo, in one screen

| Path | What it is |
|---|---|
| **`CLAUDE.md`** | The Map — identity + routing + the laws. Loads every task. |
| **`LOOP.md`** | The engine — goal → reality → ONE move → do → log → repeat. |
| **`LOG.md`** | The diary — one append per lap: what happened + the lesson. |
| **`install.sh`** | The setup button — stands up a rig from a fresh clone. |
| **`loop-tick.sh`** | The heartbeat — runs one lap of the loop. |
| **`keys/`** | The self-healing key vault (see below). |
| **`work/`** | The work-OUT conductor — `orders/` queue; the loop builds ONE. |
| **`archive/`** | The compost room — finished work-orders land here, never deleted. |

The DNA is just three files: **CLAUDE.md** (the Map), **LOOP.md** (the engine),
**LOG.md** (the memory). Keep each ≤ one screen — routers, not brain dumps.

---

## Keys (secrets, handled once)

Real key values live in **one master: a 1Password vault named `Rig Keys`**. This repo
ships only the *packing list* (`keys/keys.manifest.yml`) — never a secret. A fresh rig
runs `keys-sync` once and is whole; `keys-doctor` verifies every key is delivered and
auto-heals drift. Full detail: [`keys/README.md`](keys/README.md).

```bash
./keys/keys-sync       # pull every key from 1Password → its destinations
./keys/keys-doctor     # check everything has its key (auto-heals); used on boot
```

---

## Philosophy

- **Own your context, no vendor lock-in.** The durable layer (this repo + the folders)
  is yours; the brain (LLM) and the window (UI) are swappable plugs.
- **Keep it minimal.** The moment it feels heavy, something went wrong.
- **Reversible by default.** Copy don't move, archive never delete, version everything.
- **Folders over agents** — the JVC method (credit: Jake Van Clief).

## License

[MIT](LICENSE) — see the file. Swap it if you want a different posture.

## Lineage

Earlier public artifacts of this project live in [`archive/`](archive/):
the Build-3 kit (`archive/build-3-kit/`) and the original one-page rig
explainer (`archive/rig-explainer/`). Historical, unmaintained, kept with
full git history. See `archive/CONTEXT.md`.
