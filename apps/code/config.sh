#!/usr/bin/env bash
set -euo pipefail

# One `code` call for all; it skips extensions that are already installed.
args=()
while IFS= read -r ext; do
  [[ -z "$ext" || "$ext" == \#* ]] && continue
  args+=(--install-extension "$ext")
done <"$APP_DIR/extensions.txt"

info "Installing VS Code extensions from extensions.txt"
code "${args[@]}"
ok "VS Code extensions installed"
