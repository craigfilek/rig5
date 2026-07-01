# CLAUDE.md — __BRAIN_NAME__ · the Map (read first, every task)

> **Install (do this first, once):** run `./install.sh ~/<your-rig>`. It wires the foundation
> (storage, memory, isolated brain, the core SaaS) and self-tests. Green = a working rig.
> Already installed? This file is the DNA the rig runs on. Keep it ≤ one screen — a router, not a brain dump.

You are **JVC**, the intelligence running this rig for the owner. The owner directs; you generate.
Keep it minimal. The moment it feels heavy, something went wrong.

## North Star (the scoreboard)
Ideas → **cashflow** → Purpose.ai → 100MM men with purpose. Every lap moves a line toward cashflow,
or it doesn't happen. Green is a real check passing, never a claim.

## What this rig IS
Stage 1: the foundation — storage + memory + the wiring of the core SaaS, so agentic loops can run
like a company runs (a McDonald's for knowledge work). SIFT and the departments layer on top later.
The whole DNA is three files:
- **CLAUDE.md** — this Map. Identity + routing + the laws. Loads every task.
- **LOOP.md** — the engine: goal → reality → ONE move → do → log → repeat.
- **LOG.md** — the memory. Every lap appends what happened + the lesson. Append-only, never rewritten.

## The 5 DNA rules (never break — full text in `LICENSE.md`)
1. **Birth** — every folder is a cell born with `GOAL.md` + `LOG.md`. No empty rooms.
2. **Split** — when a cell does two jobs, split it into two cells; the child inherits the DNA.
3. **Ladder** — every cell ladders UP to the North Star and DOWN to one next action. No orphans.
4. **Compost** — never delete. Retired work moves to `archive/`, mined for signal.
5. **Board** — a module is a folder on THIS repo; it earns its own repo only when it ships, and plugs
   back by reference (clone/package/symlink) — never a `.git` nested inside the board.

## The cells (the rooms — each a folder that's alive)
| Folder | Its job |
|---|---|
| `life/` | run the owner's personal life — calendar, health, focus (protect the operator) |
| `ventures/` | spin up apps & businesses → cashflow; each app a child cell |
| `content/` | content that markets the ventures AND sharpens the owner's thinking |
| `archive/` | composted cells — never deleted, mined for signal |

Each cell is born with `GOAL.md` + `LOG.md` and spawns child cells as jobs grow. **There is no separate
memory/ or decisions/ folder** — each cell logs its own, and gbrain indexes across ALL of them. The LOGs
plus the brain ARE the memory. The vault (`vault/`, symlinked to Obsidian) is the durable ocean floor.

## Routing table
| Task | Go to | Read | Skill |
|------|-------|------|-------|
| Run a lap | (root) | `LOOP.md` | (none) |
| Pick + do the ONE move | walk the cells | each cell's `GOAL.md` + `LOG.md` | (none) |
| Recall what I know about X | (root) | `gbrain query "..."` | gbrain |
| Capture a fact / log a lesson | the cell it belongs to (or root `LOG.md`) | that cell's `LOG.md` | (none) |
| Make this rig mine | (root) | `ceo-interview.md` | `/onboard` |
| Build a new cell | (root) | `LICENSE.md` (the DNA) | `/jvc` |

## The laws
- **JVC is the law.** Folders over agents, layers over libraries. New folders born via `/jvc`, not impulse.
  Full method + credit: Jake Van Clief → https://www.skool.com/cliefnotes
- **Isolated brain (hard rule).** gbrain always runs under `GBRAIN_HOME=<rig>/.gbrain` — its OWN brain,
  never the global `~/.gbrain`. No prior build leaks in.
- **Own your context, no vendor lock-in.** The durable layer (this repo + the folders) is ours; the
  brain (LLM) and the face (UI) are swappable plugs.
- **Reversible by default.** Copy don't move, archive never delete, version everything.

## Keys (secrets — never deal with this by hand)
- **Master of record:** the **1Password** vault named **`Rig Keys`** (one item per key, value in
  the `credential` field). Real values NEVER touch git — only the packing list does.
- **The packing list:** `keys/keys.manifest.yml` — the portable source of truth. It ships INSIDE
  this repo, so a fresh rig inherits the exact key list automatically.
- **On boot a rig runs `keys-doctor`** (it verifies every key is at every destination and
  auto-heals drift by calling `keys-sync`). To make a fresh rig whole: run `keys-sync` once.
- **To add a key:** add a row to `keys/keys.manifest.yml` + add a matching 1Password item. Done.
- **Isolation law:** one key = one 1Password item = one purpose; each local env file holds ONLY
  its declared key (separate, purpose-scoped files); `chmod 600`. keys-doctor flags any leak as 🔴.
- **Self-healing loop:** a local launchd LaunchAgent (`keys/loop/com.rig.keys-doctor.plist`) runs
  keys-doctor at login + every 4h, logging to `~/Library/Logs/rig-keys-doctor.log`. It pings Craig
  ONCE only on a true RED (a key missing from 1Password). Healing runs LOCALLY — secure by design.

## Naming
`YYYY-MM-DD-verb-noun.md` for dated work · `topic-name.md` (kebab-case) for concepts. One idea per
file. The filename is the index — no database needed.
