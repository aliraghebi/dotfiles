# dotfiles

A personal dotfiles manager for macOS and Linux. Installs, configures, and removes per-app configs via symlinks — with a clean CLI, dependency resolution, and safe backup/restore.

## Quick start

```bash
# Remote install (bootstraps everything)
sudo bash -c "$(curl -sL https://github.com/aliraghebiii/dotfiles/raw/main/install.sh)"

# Or, if you already have the repo cloned
bash install.sh
```

The installer will:
1. Install prerequisites (`git`, `curl`, `jq`)
2. Clone the repo to `~/.dotfiles`
3. Symlink the CLI to `~/.local/bin/dotfiles`

Make sure `~/.local/bin` is in your `PATH`:

```bash
export PATH="$HOME/.local/bin:$PATH"
```

## CLI usage

```
dotfiles <command> [app]

  install   <app>   Install and configure an app
  config    <app>   Configure an app (must already be installed)
  upgrade   [app]   Upgrade an app to the latest version (no app = all configured)
  remove    <app>   Remove an app's config links
  uninstall <app>   Remove an app's config links and uninstall its software
  update            Pull latest dotfiles from git
  list              List all apps and their status
```

### Examples

```bash
dotfiles list              # see all apps and their status
dotfiles install neovim    # install + symlink config
dotfiles config zsh        # re-apply config links for zsh
dotfiles upgrade neovim    # upgrade neovim, prompting per dependency
dotfiles upgrade           # upgrade every configured app
dotfiles remove kitty      # remove symlinks, restore any backups
dotfiles uninstall btop    # remove symlinks and uninstall btop itself
dotfiles update            # git pull latest
```

`upgrade` touches software only — it never re-links configs or runs `config.sh`.
For each entry in the app's `APP_DEPS` it asks `[Y/n/a]` before upgrading that
dependency too (empty answer = yes).

`uninstall` is `remove` plus the software itself. Installing records every
package, binary and directory it puts on the machine as an *artifact* in the
state file; uninstall prints that list, asks `[y/N]`, then reverses it
newest-first. `install.sh` is never re-run, so install code can never execute
while something is being removed.

```
[ Uninstalling fonts ]
  → Will remove:
      brew_cask  font-jetbrains-mono
      apt        fonts-firacode   (present before dotfiles)
      path       /home/me/.local/share/fonts/JetBrainsMono
  ! Still depended on by: neovide
  Uninstall 'fonts' — remove its config links and everything above? [y/N]
```

Artifacts flagged *present before dotfiles* were already installed when this
tool first saw them; they are still listed and still removed, so the prompt
shows you exactly what you are agreeing to. Apps configured before artifact
tracking existed have no records — `uninstall` says so and removes only the
config links. Re-run `dotfiles install <app>` to record them.

## Apps

| App | Platform | Description |
|---|---|---|
| ansible | macOS, Linux | Ansible — agentless configuration management and automation |
| brew | macOS | Homebrew package manager |
| btop | macOS, Linux | Resource monitor — CPU, memory, disks, network, processes |
| chrome | macOS, Linux | Google Chrome web browser |
| delta | macOS, Linux | delta — syntax-highlighting pager for git, diff and grep |
| docker | macOS, Linux | Docker container platform |
| fonts | macOS, Linux | System fonts — JetBrains Mono, Fira Code, Nerd Fonts, Vazirmatn |
| git | macOS, Linux | Git version control |
| go | macOS, Linux | Go programming language and toolchain |
| gopass | macOS, Linux | Password manager backed by git |
| gpg | macOS, Linux | GNU Privacy Guard |
| just | macOS, Linux | just — command runner for project-specific recipes |
| k9s | macOS, Linux | Kubernetes CLI dashboard |
| keys | macOS, Linux | Add SSH public keys from GitHub to authorized_keys |
| kitty | macOS | GPU-accelerated terminal emulator |
| macos | macOS | macOS system defaults |
| mise | macOS, Linux | mise — polyglot runtime and tool version manager |
| mole | macOS | Mac cleanup, app uninstaller, disk analyzer and monitor |
| neovide | macOS | GPU-accelerated GUI frontend for Neovim |
| neovim | macOS, Linux | Hyperextensible Vim-based text editor |
| orbstack | macOS | OrbStack — fast Docker and Linux VMs, Docker Desktop replacement |
| raycast | macOS | Raycast launcher — app search, window management, script commands |
| slack | macOS | Slack desktop application |
| starship | macOS, Linux | Cross-shell prompt |
| tmux | macOS, Linux | Terminal multiplexer |
| vim | macOS, Linux | Vi IMproved text editor |
| wakatime | macOS, Linux | WakaTime coding activity tracker |
| xh | macOS, Linux | xh — friendly and fast tool for sending HTTP requests |
| zsh | macOS, Linux | Z shell |

## How it works

Each app lives under `apps/<name>/` and can have:

- `meta.sh` — metadata: name, binary, OS support, config file mappings, dependencies
- `install.sh` — package install (via `brew`, `apt`, `pacman`, or a custom function)
- `upgrade.sh` — overrides individual `install.sh` steps on `dotfiles upgrade`
- `uninstall.sh` — extra cleanup on `dotfiles uninstall`, before the software goes
- `config.sh` — post-link setup script (idempotent)
- `remove.sh` — cleanup script run on `dotfiles remove` / `uninstall`
- `config/` — files that get symlinked into `$HOME`

On `install` or `config`, the manager reconciles symlinks: it creates new links, removes stale ones, and backs up any files that were in the way. On `remove`, it unlinks everything and restores those backups.

Installs record their artifacts (`brew`, `apt`, `npm`, a path, …) in the same
state file, which is what makes `uninstall` reversible without re-running any
install code.

State is tracked in a JSON file:
- macOS: `~/Library/Application Support/dotfiles/state.json`
- Linux: `~/.local/state/dotfiles/state.json`

## Adding a new app

```
apps/<name>/
  meta.sh        # required
  install.sh     # optional
  upgrade.sh     # optional
  uninstall.sh   # optional
  config.sh      # optional
  remove.sh      # optional
  config/        # optional — mirrors $HOME structure
```

Minimal `meta.sh`:

```bash
APP_OS="macos,linux"
APP_BINARY="mytool"
APP_DESCRIPTION="My tool"
APP_CONFIGS=(
  "config/.config/mytool : ~/.config/mytool"
)
```

Then verify:

```bash
dotfiles install <name>
dotfiles config  <name>
dotfiles remove  <name>
dotfiles list
```
