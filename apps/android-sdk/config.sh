#!/usr/bin/env bash
set -euo pipefail

# Same root IntelliJ and Android Studio use by default.
sdk_root="$HOME/Library/Android/sdk"
JAVA_HOME="$(/usr/libexec/java_home -v 21)"
export JAVA_HOME

info "Accepting Android SDK licenses"
sdkmanager --sdk_root="$sdk_root" --licenses < <(yes) >/dev/null

info "Installing Android SDK packages"
sdkmanager --sdk_root="$sdk_root" \
  "cmdline-tools;latest" \
  "platform-tools" \
  "platforms;android-35" \
  "platforms;android-37.0" \
  "sources;android-37.0" \
  "build-tools;35.0.0" \
  "build-tools;36.0.0" \
  "ndk;28.2.13676358" \
  "emulator" \
  "system-images;android-35;google_apis;arm64-v8a"
ok "Android SDK ready at $sdk_root"
