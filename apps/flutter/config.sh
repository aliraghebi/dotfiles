#!/usr/bin/env bash
set -euo pipefail

# The cask leaves Flutter's files quarantined, and Gatekeeper kills its engine tools (gen_snapshot, font-subset, impellerc) at
# launch because they are signed but not notarized: release builds then fail with exit code -9.
flutter_root="$(brew --prefix)/share/flutter"
info "Clearing macOS quarantine from the Flutter SDK"
xattr -dr com.apple.quarantine "$flutter_root"
ok "Flutter SDK cleared for Gatekeeper"
