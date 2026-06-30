# keys/ — the rig's master keys vault

**The problem this kills:** a GitHub Action (or any rig) breaks because a secret key
— like `TELEGRAM_BOT_TOKEN` — wasn't where it needed to be. That class of breakdown
becomes impossible here.

**The idea in one line:** keys live in **one master** (1Password), and **every rig you
ever build reads from it**. You never copy keys around by hand again.

---

## The three pieces

| Piece | Nickname | What it does |
|---|---|---|
| `keys.manifest.yml` | the **packing list** | The single list of every key the rig needs and exactly where each one must be delivered (a GitHub secret, a local env file, the macOS keychain). The list — never the actual key values. |
| `keys-sync` | the **delivery truck** | Reads the packing list, pulls each real value from 1Password, and drops it at every destination. Safe to run as many times as you like. |
| `keys-doctor` | the **smoke alarm** | Checks that every destination *actually has* its key. If 1Password has a key but somewhere is missing it, it **auto-heals** by calling the delivery truck. Rides inside the rig's health check so a green lamp also means "keys are good." |

The master of record is **1Password**. The real key values never touch git — only the
packing list does.

---

## The ONE setup step (do this once)

The 1Password command-line tool needs permission to read your vault. Flip one toggle:

> Open the **1Password desktop app** → **Settings** → **Developer** →
> turn **ON** "**Integrate with 1Password CLI**".

That's it. Until you flip it, `keys-sync` and `keys-doctor` won't crash — they'll show an
**amber** message reminding you of this exact step.
(Details: https://developer.1password.com/docs/cli/app-integration/)

You also need a 1Password vault named **`Rig Keys`** with one item per key (put each
value in the default **`credential`** field).

---

## Everyday use

```bash
./keys/keys-sync       # push every key from 1Password to every destination
./keys/keys-doctor     # check everything has its key (auto-heals drift); use in boot
./keys/keys-sync TELEGRAM_BOT_TOKEN   # push just one key by name
```

What the statuses mean in `keys-doctor`:

- ✅ **GREEN** — every key is delivered everywhere. Nothing to do.
- 🟡 **AMBER** — fine, no action needed *right now* (usually: 1Password isn't signed in yet — flip the toggle above).
- 🔴 **RED** — a real gap: a key is **missing from 1Password**. It tells you exactly which
  key to paste and where. This is the only case that fails the check.

---

## Isolation (every key kept 100% separate)

The rule: **one key = one 1Password item = one purpose**, and every key is delivered ONLY
to the destinations in its own manifest block — nowhere else. There is no shared "dump
every key into one .env" file. Each local env file is **purpose-scoped** — named for its
single consumer (e.g. `~/.config/rig/keys.d/anthropic.env` holds only the Anthropic key,
`zeroentropy.env` holds only the ZeroEntropy key). So if one file ever leaked, it could
expose only its one key, never the others.

Tight perms are enforced automatically: every env file is `chmod 600` (owner-only) and its
parent dir is `chmod 700`, so nothing is ever world-readable.

`keys-doctor` runs an **isolation audit**: it reads the env-var *names* (never values) in
each managed file and flags — as a 🔴 line — any key that landed in a file it was **not**
declared for. A leak or drift can't hide.

---

## The self-healing loop (why you never deal with this again)

A macOS **launchd LaunchAgent** (`keys/loop/com.rig.keys-doctor.plist`) runs `keys-doctor`
**at login and every 4 hours**. `keys-doctor` auto-heals drift on its own, so most laps
just confirm green. Every run is logged to `~/Library/Logs/rig-keys-doctor.log`.

**It pings you ONCE, only on a true RED** — a key genuinely missing from 1Password (which
can't self-heal) or an isolation violation. You get a macOS notification + a one-line TODO
in `~/Library/Logs/rig-keys-todo.log`. It stays **silent** when everything's green or just
amber (1Password signed out). No nagging.

**Why this is secure:** the healing runs **LOCALLY on your Mac**, where the 1Password app
and Touch ID live. Keys are read from 1Password and written only to their local
destinations — or pushed to GitHub as **already-encrypted** secrets via `gh`. No secret
value ever leaves the Mac in the clear, and nothing secret ever lives in CI.

`install.sh` installs and loads this loop idempotently (safe to re-run; it never errors if
`launchctl` is unavailable). To check or reload it by hand:

```bash
launchctl list | grep com.rig.keys-doctor                 # is it loaded?
launchctl bootstrap gui/$(id -u) ~/Library/LaunchAgents/com.rig.keys-doctor.plist   # load
launchctl bootout  gui/$(id -u)/com.rig.keys-doctor        # unload
```

> Cloud CI can't reach 1Password without a service-account token, so we deliberately put
> **no secrets in GitHub Actions**. The loop lives on the Mac on purpose.

---

## How drift heals itself

You rebuild a rig, or someone deletes a GitHub secret, or a fresh laptop is missing a
local key. Run the health check (the loop does this for you every 4h). `keys-doctor`
notices the destination is empty, sees that 1Password still has the value, and calls
`keys-sync` to put it back — automatically. No human re-typing keys.

---

## How to add a new key

1. In 1Password, open the **`Rig Keys`** vault and add a new item. Put the secret value
   in the default **`credential`** field. Name the item something clear (e.g. `OpenAI API Key`).
2. Open `keys.manifest.yml` and add a block, copying the shape of the ones already there.
   Give it its **own purpose-scoped** env file (isolation — never share a file):
   ```yaml
   - name: OPENAI_API_KEY
     op_item: "OpenAI API Key"     # must match the 1Password item name exactly
     op_field: credential
     destinations:
       - type: local_env
         path: ~/.config/rig/keys.d/openai.env   # its OWN file — holds only this key
         var: OPENAI_API_KEY
   ```
3. Run `./keys/keys-sync`. Done.

Destination types you can use:

- `local_env` — write `VAR=value` into a `.env`-style file (`path`, `var`).
- `github_secret` — set a GitHub Actions secret on a repo (`repo` = `owner/name`, `name`).
- `keychain` — store in the macOS login keychain (`service`, optional `account`).

---

## Wiring it into a rig's boot / health check

Add this one line to the rig's boot or health script so a green lamp also verifies keys:

```bash
keys-doctor
```

It exits `0` when everything is green (or amber-by-design), and non-zero **only** on a
real RED gap — so it's safe to gate a "rig is healthy" check on it without false alarms.

### Optional: put the tools on your PATH

So you can type `keys-doctor` from anywhere (instead of the full path), symlink the two
scripts into `~/.local/bin` once:

```bash
mkdir -p ~/.local/bin
ln -sf "$(pwd)/keys/keys-sync"   ~/.local/bin/keys-sync
ln -sf "$(pwd)/keys/keys-doctor" ~/.local/bin/keys-doctor
```

(Make sure `~/.local/bin` is on your `PATH`.)

---

## Why this stays current with whatever rig we build

The packing list (`keys.manifest.yml`) travels **inside this installer repo** — so it
ships with every rig you stand up. The secret *values* live in **1Password**, which
**outlives any single rig**. So when you rebuild from scratch, the new rig already has the
packing list, and one run of `keys-sync` pulls every value back into place. The rig is
whole again in one command — and it can never silently drift, because `keys-doctor` is
watching from inside the health check.
