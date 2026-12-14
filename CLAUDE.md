# Project Reference — dotfiles CLI

Personal dotfiles manager. Supports **macOS** and **Ubuntu/Linux** today; more
targets (Arch, Windows, ...) may land later — keep OS-specific logic behind
`lib/os.sh` so new OSes plug in cleanly. Cloned to `~/.dotfiles`; single CLI at
`bin/dotfiles`. The framework is stable — typical work is **adding apps**,
**adding features**, **fixing bugs**. `lib/` / `bin/` changes are fine when a
feature needs them; hold the clean-code bar and add tests for any `lib/` change.

> **This repo is PUBLIC.** Never commit sensitive or personal data: API keys,
> tokens, passwords, SSH/GPG private keys, emails, absolute `~/` paths, or
> machine-specific identifiers. When adding an app that symlinks a config into
> the repo, audit the file first — anything host-specific or secret belongs in
> a machine-local file (e.g. `settings.local.json`), not here. Beware configs
> that apps rewrite at runtime (e.g. `~/.claude/settings.json`): re-check them
> before pushing, since a tool may inject a secret after you first add them.

---

## Commands

| Command | Behaviour |
|---|---|
| `dotfiles install <app>` | install dispatch → reconcile links → `config.sh` |
| `dotfiles config <app>`  | verify `APP_BINARY` → reconcile links → `config.sh` |
| `dotfiles upgrade <app>` | prompt per dep → upgrade dispatch (no links, no `config.sh`) |
| `dotfiles upgrade`       | same, for every app with `status: configured` |
| `dotfiles remove <app>`  | unlink → revert backups → `remove.sh` |
| `dotfiles uninstall <app>` | show plan → warn dependents → confirm → unlink → revert backups → `remove.sh` → `uninstall.sh` → reverse recorded artifacts |
| `dotfiles preset [name…]` | no name: list presets; else `install` every app of each preset in order, de-duplicated (skips unsupported-OS and already-configured apps; continues past failures, exits 1 with the list) |
| `dotfiles update`        | `git pull` only |
| `dotfiles list`          | all apps with OS tag + status |

---

## Per-app structure

```
apps/<n>/
  meta.sh       # required — metadata only, no side effects
  install.sh    # optional — install_brew / install_pacman / install_apt / install
  upgrade.sh    # optional — overrides individual install.sh steps on upgrade
  uninstall.sh  # optional — extra cleanup on uninstall, before artifacts go
  config.sh     # optional — post-link script
  remove.sh     # optional — post-unlink script
  config/       # optional — files symlinked into $HOME
```

### `meta.sh`

```bash
APP_OS="macos,linux"          # "macos" | "linux" | "macos,linux"
APP_BINARY="nvim"             # checked by `config`; "" skips check
APP_DESCRIPTION="Neovim"
APP_DEPS=("gpg")              # other apps installed first if missing
APP_CONFIGS=(
  "config/.config/nvim : ~/.config/nvim"
  "config/init-macos.lua : ~/.config/nvim/init-macos.lua : macos"
)

NVIM_PLUGIN_DIR="..."         # app-private vars — prefix with app name
```

- `APP_CONFIGS` entry: `"src : dst"` or `"src : dst : os_tag"`. `src` is
  relative to the app dir; `dst` supports `~`; `os_tag` is `macos` or `linux`.
- `APP_DEPS` prompts `[y/N/a]` per missing dep; `a` = yes-to-all; any `N` aborts.
  Each dep installs via the full `cmd_install` flow. A dep counts as present when
  its `APP_BINARY` is on `PATH`, or — for deps with no binary — when its state
  status is `configured`. Deps not supported on the current OS are skipped.
- Defaults if omitted: `APP_OS="macos,linux"`, `APP_BINARY=""`, `APP_TYPE=""`,
  `APP_DEPS=()`, `APP_CONFIGS=()`.
- `APP_TYPE="action"`: skips state, reconciliation, and `remove`; shows `~ Action` in `dotfiles list`. For one-shot apps with no managed links.
- `meta.sh` sets variables only — never runs commands, never has side effects.

### `install.sh` dispatch

1. `install_brew` defined + brew present → call; hard-fail on error.
2. else `install_pacman` defined + pacman present → call; hard-fail on error.
3. else `install_apt` defined + apt present → call; hard-fail on error.
4. then `install` defined → call; hard-fail on error.
5. File exists but nothing ran → hard-fail.
6. File missing → skip silently (valid for config-only apps).

### `upgrade.sh` — only when `install.sh` cannot upgrade itself

`dotfiles upgrade` re-runs **`install.sh`** with `lib/pkg.sh` in upgrade mode, so
every `require_*` call upgrades instead of skipping. Most apps need no
`upgrade.sh` at all.

Write one only when a step is hand-rolled and self-guarding (`command_exists x &&
return`), which makes it a no-op on upgrade. It defines `upgrade_brew` /
`upgrade_pacman` / `upgrade_apt` / `upgrade`; each **replaces just that slot**,
and any slot it does not define falls back to the `install_*` counterpart running
in upgrade mode. Same dispatch order as `install.sh`. Sourced after `install.sh`,
so helpers defined there are in scope — factor shared logic into a `_app_*`
function rather than copying it.

- `install.sh` missing → the app is skipped; nothing to upgrade.
- Upgrade never touches symlinks, `config.sh`, or state. Run `dotfiles config
  <app>` afterwards if an upgrade changed what the config must look like.
- Custom install code can branch on `pkg_upgrading` instead of shipping an
  `upgrade.sh` when the difference is a single guard.

### Artifacts — how uninstall knows what to remove

**`dotfiles uninstall` never runs `install.sh`.** Install code must never
execute while removing something. Instead, installing *records* what it put on
the machine, and uninstall reverses those records newest-first.

Every `require_*` records its own artifact automatically — apps get this for
free. Hand-rolled install steps record theirs with `pkg_record <kind> <id>
[owned]`:

```bash
git clone "$url" "$dir"
pkg_record path "$dir"                    # owned defaults to true
pkg_record root_path /usr/local/go        # needs sudo to remove
pkg_record apt docker-ce false            # already there before us
```

- Kinds: `brew`, `brew_cask`, `apt`, `pacman`, `cargo`, `npm`, `pip`, `path`,
  `root_path`. `pkg_remove_artifact` in `lib/pkg.sh` owns the reverse of each —
  add a kind there, never inline a removal in an app.
- `owned=false` means it was already installed when we got there. It does not
  block removal — the confirm prompt lists it, flagged, and the user decides.
- Re-recording the same `(kind, id)` is a no-op, so `install` stays idempotent
  and a re-run never downgrades ownership.
- `require_script` records nothing — a vendor script can drop anything. The
  caller records what it knows (`apps/just/install.sh`).
- Apps configured before artifacts existed have no records; `uninstall` says so
  and removes links only. Re-running `install` re-records them.

### `uninstall.sh` — side effects only

A plain script, same shape as `remove.sh` (no functions, no dispatch). Sourced
during `uninstall`, **before** artifacts are removed, so the software is still
present. Only for side effects that are not artifacts — `apps/zsh/uninstall.sh`
puts the login shell back before zsh is deleted. Anything that is a file, a
directory, or a package belongs in `pkg_record`, not here.

Uninstall does **not** touch dependencies — it only warns which configured apps
still list this one in `APP_DEPS`.

### `config.sh` / `remove.sh`

Plain scripts, no functions, no state writes. All `lib/*` helpers in scope.
Must be **idempotent** — re-runs are expected and must be safe.

---

## Presets

`presets/<name>.sh` sets `PRESET_DESCRIPTION` and `PRESET_APPS=(...)` — nothing
else. Each app runs as a separate `dotfiles install` process so a failure keeps
hard-fail semantics but does not stop the rest. `tests/test_presets.sh` fails if
a preset names an app that does not exist. All named presets are validated
before anything installs. `-y`/`--yes` (any command, any position) sets
`DOTFILES_YES=1`: dependency prompts are answered yes; real input prompts
(e.g. the WakaTime API key) still ask.

---

## Reconciliation (runs on `install` and `config`)

1. Desired set = `APP_CONFIGS` filtered by current OS.
2. Current set = `links[]` in state.
3. Remove links not in desired → revert backup if present.
4. Create links new in desired → back up any pre-existing regular file.
5. Skip links already correct.

Each action writes state immediately — never batched.

---

## State file

- macOS: `$HOME/Library/Application Support/dotfiles/state.json`
- Linux: `${XDG_STATE_HOME:-$HOME/.local/state}/dotfiles/state.json`

```json
{ "nvim": { "status": "configured", "configured_at": "...",
  "links": [ { "src": "...", "dst": "..." } ], "backups": [],
  "artifacts": [ { "kind": "brew", "id": "neovim", "owned": true } ] } }
```

`status`: `configured` | `configuring` | `removing`.
Only `links`, `backups` and `artifacts` are tracked — never `config.sh`
outcomes, never arbitrary data. `artifacts` is append-ordered; uninstall walks
it in reverse. **All reads/writes go through `lib/state.sh`.**

---

## Library surface (use these — do not re-implement)

| Module | Functions |
|---|---|
| `lib/log.sh`   | `info`, `ok`, `warn`, `error`, `step` |
| `lib/os.sh`    | `is_macos`, `is_linux`, `os_name`, `linux_distro`, `is_brew`, `is_apt`, `dotfiles_state_file` |
| `lib/utils.sh` | `command_exists`, `ensure_dir`, `download_file`, `add_line_to_file`, `is_ci` |
| `lib/link.sh`  | `safe_link`, `safe_unlink` |
| `lib/state.sh` | all state read/write (jq-based) |
| `lib/pkg.sh`   | `require_brew[_cask/_tap]`, `require_apt`, `require_pacman`, `require_cargo`, `require_go`, `require_npm`, `require_pip`, `require_gh_release`, `require_script` (all idempotent); `brew_cask_installed`, `pkg_set_mode`, `pkg_upgrading`, `pkg_set_app`, `pkg_record`, `pkg_remove_artifact` |

---

## Clean-code rules (enforced — review every change against this list)

**DRY — use the library, do not recreate it.**
- Package install? `require_*`. Never inline `brew install` / `apt-get install` / `curl | sh`.
- Symlink? `safe_link` / `safe_unlink`. Never raw `ln -s` or `rm`.
- Logging? `info` / `ok` / `warn` / `error` / `step`. Never raw `echo` with colors.
- OS check? `is_macos` / `is_linux` / `os_name`. Never re-parse `uname`.
- State? `lib/state.sh` only. Never `jq`, `grep`, `sed`, `awk` on `state.json` elsewhere.

**SRP — one job per unit.**
- `meta.sh` declares, never acts. `install.sh` installs packages, nothing else.
  `config.sh` configures, `remove.sh` cleans up what `config.sh` created.
- Library modules own their domain. Cross-module duplication is a bug — extend
  the owning module instead.

**YAGNI / no speculative abstraction.**
- No flags, hooks, or config knobs without a current caller. No "future-proof"
  parameters. Three similar lines beat a premature helper.
- No dead code, commented-out blocks, or `TODO` placeholders. Delete instead.

**Fail fast, fail loud.**
- `set -euo pipefail` on every script. Hard-fail on install errors — never
  swallow with `|| true` unless the value is explicitly optional (document why).
- Validate at boundaries (user input, external commands). Trust internal helpers.

**Idempotency is mandatory.**
- `install` / `config` / `remove` must be safely re-runnable. Check state before
  acting; mutate state immediately after acting.

**No hidden coupling.**
- App-private vars in `meta.sh` must be prefixed with the app name
  (`GOPASS_REPO`, not `REPO`).
- Apps never read another app's state, files, or vars. Cross-app dependencies
  go through `APP_DEPS` only.

**Comments explain *why*, not *what*.**
- Default to no comment. Add one only for non-obvious constraints, subtle
  invariants, or workarounds — never to restate the code.

---

## Coding standards

- `#!/usr/bin/env bash` on every script. **Bash 3.2 compatible** — no
  `declare -A`, `mapfile`, `readarray`, `${var,,}`.
- 2-space indent; `local` every function var; `[[ ]]` not `[ ]`; quote `"$var"`.
- Raw ANSI escapes for color — no `tput`. No `set -x` in shipped files.

---

## Testing — mandatory for every `lib/` change

Every new function or behaviour change in `lib/` needs a matching test before
the work is done. Tests live in `tests/test_<module>.sh` and run via
`bash tests/run_all.sh`.

- Framework: `tests/unit.sh` (defines `assert_equals`, `assert_retval`,
  `assert_contains`, `assert_file_exists`, `assert_symlink`, `assert_not_exists`,
  `run_tests`).
- Functions prefixed `test_` are auto-discovered. Use `_setup` / `_teardown`
  with `trap _teardown RETURN` for temp dirs.
- Isolate with `mktemp -d` — never write inside the repo.
- Stub `brew`, `apt-get`, `cargo`, `curl` via shell functions — no real package
  managers, no network, no sleeps.

---

## Adding a new app

1. `apps/<n>/meta.sh` — set `APP_OS`, `APP_BINARY`, `APP_DESCRIPTION`, `APP_CONFIGS`.
2. `install.sh` if a package must be installed (prefer `require_*`).
3. `config/` mirroring `$HOME` for files that symlink in.
4. `config.sh` / `remove.sh` only if post-link setup is needed.
5. `upgrade.sh` only if an `install.sh` step cannot upgrade itself;
   `uninstall.sh` only for a side effect that is not an artifact.
   Any hand-rolled install step must `pkg_record` what it leaves behind.
6. Verify: `dotfiles install <n>` → `dotfiles config <n>` → `dotfiles upgrade <n>`
   → `dotfiles remove <n>`, then `dotfiles list`.

---

## Known constraints

- `remove` only unlinks; `uninstall` also removes the package.
- No `install all`; use presets (`presets/*.sh`) to install a group of apps.
- `update` is `git pull` only — no auto-reconfig. `upgrade` is the app-level one.
- `upgrade` needs an interactive TTY to prompt for deps; non-interactive runs
  upgrade the named app only.
- `bin/dotfiles` is always a symlink.
- `install.sh` uses `$SUDO_USER` to resolve the real home under sudo.
- Distro-level branching lives in `install.sh` — never in `meta.sh`.
