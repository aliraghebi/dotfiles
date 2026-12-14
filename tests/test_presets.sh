#!/usr/bin/env bash
set -euo pipefail

TESTS_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
DOTFILES_DIR="$(dirname "$TESTS_DIR")"
source "$TESTS_DIR/unit.sh"

# A typo'd app name would only surface mid-install otherwise.
test_every_preset_app_exists() {
  local file app
  for file in "$DOTFILES_DIR"/presets/*.sh; do
    PRESET_APPS=()
    source "$file"
    for app in "${PRESET_APPS[@]}"; do
      [[ -f "$DOTFILES_DIR/apps/$app/meta.sh" ]] || { echo "  FAIL: $(basename "$file") lists unknown app '$app'" >&2; return 1; }
    done
  done
}

test_preset_command_lists_and_rejects_unknown() {
  assert_retval 0 "$DOTFILES_DIR/bin/dotfiles" preset
  assert_retval 1 "$DOTFILES_DIR/bin/dotfiles" preset no-such-preset
  assert_retval 1 "$DOTFILES_DIR/bin/dotfiles" preset shell no-such-preset
}

run_tests
