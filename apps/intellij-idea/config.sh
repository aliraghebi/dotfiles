#!/usr/bin/env bash
set -euo pipefail

# The CLI hands off to a running IDE instead of installing, so it must be closed.
if pgrep -qx idea; then
  warn "IntelliJ IDEA is running — quit it and re-run 'dotfiles config intellij-idea' to install plugins"
  exit 0
fi

idea_bin="/Applications/IntelliJ IDEA.app/Contents/MacOS/idea"
[[ -x "$idea_bin" ]] || { warn "IntelliJ IDEA not found, skipping plugins"; exit 0; }

info "Installing IntelliJ plugins from plugins.txt"
grep -v '^#' "$APP_DIR/plugins.txt" | xargs "$idea_bin" installPlugins
ok "Plugins installed"
