#!/usr/bin/env bash
# macOS system defaults

step "Applying macOS defaults"

# Close any open System Preferences panes to prevent overrides
osascript -e 'tell application "System Preferences" to quit' 2>/dev/null || true

# ── Siri ─────────────────────────────────────────────────────────────────────
defaults write com.apple.assistant.support 'Assistant Enabled' -bool false
defaults write com.apple.assistant.backedup 'Use device speaker for TTS' -int 3
defaults write com.apple.SetupAssistant 'DidSeeSiriSetup' -bool true
defaults write com.apple.systemuiserver 'NSStatusItem Visible Siri' 0
defaults write com.apple.Siri 'StatusMenuVisible' -bool false
defaults write com.apple.Siri 'UserHasDeclinedEnable' -bool true
defaults write com.apple.assistant.support 'Siri Data Sharing Opt-In Status' -int 2

# ── General UI/UX ─────────────────────────────────────────────────────────────
# Dark mode
defaults write NSGlobalDomain AppleInterfaceStyle -string "Dark"
# Dark app icons (Settings → Appearance → Icon & widget style)
defaults write NSGlobalDomain AppleIconAppearanceTheme -string "RegularDark"

# Disable "Are you sure you want to open this application?" dialog
defaults write com.apple.LaunchServices LSQuarantine -bool false

# Expand save panel by default
defaults write NSGlobalDomain NSNavPanelExpandedStateForSaveMode -bool true
defaults write NSGlobalDomain NSNavPanelExpandedStateForSaveMode2 -bool true

# ── Keyboard ──────────────────────────────────────────────────────────────────
# Faster key repeat
defaults write NSGlobalDomain KeyRepeat -int 2
defaults write NSGlobalDomain InitialKeyRepeat -int 15

# Disable Ctrl+Space input source switching (conflicts with tmux)
/usr/libexec/PlistBuddy ~/Library/Preferences/com.apple.symbolichotkeys.plist \
    -c "Set AppleSymbolicHotKeys:60:enabled false" 2>/dev/null || true
/usr/libexec/PlistBuddy ~/Library/Preferences/com.apple.symbolichotkeys.plist \
    -c "Set AppleSymbolicHotKeys:61:enabled false" 2>/dev/null || true

# Persian – Standard input source (internally "Persian-ISIRI 2901")
osascript -l JavaScript "$APP_DIR/enable-input-source.js" com.apple.keylayout.Persian-ISIRI2901

# Show the input source switcher in the menu bar
defaults write com.apple.TextInputMenu visible -bool true

# Globe/fn key switches input source (1) instead of opening the emoji panel (2)
defaults write com.apple.HIToolbox AppleFnUsageType -int 1

# Apply keyboard shortcut and input source changes
/System/Library/PrivateFrameworks/SystemAdministration.framework/Resources/activateSettings -u

# ── sudo via Touch ID ─────────────────────────────────────────────────────────
# sudo_local survives macOS updates (unlike editing /etc/pam.d/sudo). Needs
# macOS 14+ and does not work inside tmux without pam_reattach.
if ! grep -qs '^auth[[:space:]]\+sufficient[[:space:]]\+pam_tid.so' /etc/pam.d/sudo_local; then
  echo 'auth       sufficient     pam_tid.so' | sudo tee /etc/pam.d/sudo_local >/dev/null
fi

# ── Spotlight ─────────────────────────────────────────────────────────────────
# Search Applications only — disable all other categories
defaults write com.apple.spotlight orderedItems -array \
    '{"enabled" = 1;"name" = "APPLICATIONS";}' \
    '{"enabled" = 0;"name" = "SYSTEM_PREFS";}' \
    '{"enabled" = 0;"name" = "DIRECTORIES";}' \
    '{"enabled" = 0;"name" = "PDF";}' \
    '{"enabled" = 0;"name" = "FONTS";}' \
    '{"enabled" = 0;"name" = "DOCUMENTS";}' \
    '{"enabled" = 0;"name" = "MESSAGES";}' \
    '{"enabled" = 0;"name" = "CONTACT";}' \
    '{"enabled" = 0;"name" = "EVENT_TODO";}' \
    '{"enabled" = 0;"name" = "IMAGES";}' \
    '{"enabled" = 0;"name" = "BOOKMARKS";}' \
    '{"enabled" = 0;"name" = "MUSIC";}' \
    '{"enabled" = 0;"name" = "MOVIES";}' \
    '{"enabled" = 0;"name" = "PRESENTATIONS";}' \
    '{"enabled" = 0;"name" = "SPREADSHEETS";}' \
    '{"enabled" = 0;"name" = "SOURCE";}' \
    '{"enabled" = 0;"name" = "MENU_DEFINITION";}' \
    '{"enabled" = 0;"name" = "MENU_OTHER";}' \
    '{"enabled" = 0;"name" = "MENU_CONVERSION";}' \
    '{"enabled" = 0;"name" = "MENU_EXPRESSION";}' \
    '{"enabled" = 0;"name" = "MENU_WEBSEARCH";}' \
    '{"enabled" = 0;"name" = "MENU_SPOTLIGHT_SUGGESTIONS";}'

# ── Dock ──────────────────────────────────────────────────────────────────────
defaults write com.apple.dock orientation -string "left"
defaults write com.apple.dock tilesize -int 48
defaults write com.apple.dock autohide -bool true
defaults write com.apple.dock autohide-delay -float 0
defaults write com.apple.dock show-recents -bool false
defaults write com.apple.dock show-process-indicators -bool true
defaults write com.apple.dock expose-group-apps -bool true
# Unpin all default apps; running apps still show
defaults write com.apple.dock persistent-apps -array

# ── Menu Bar Clock ────────────────────────────────────────────────────────────
defaults write com.apple.menuextra.clock ShowDate -int 1
defaults write com.apple.menuextra.clock ShowDayOfWeek -bool true
defaults write com.apple.menuextra.clock IsAnalog -bool false
defaults write com.apple.menuextra.clock Show24Hour -bool true
defaults write com.apple.menuextra.clock ShowAMPM -bool false
defaults write com.apple.menuextra.clock FlashDateSeparators -bool false
defaults write com.apple.menuextra.clock ShowSeconds -bool true


# ── Control Center ────────────────────────────────────────────────────────────
# Sound: always show in menu bar
defaults -currentHost write com.apple.controlcenter Sound -int 3

# ── Battery: show in menu bar & control center, with percentage ───────────────
defaults -currentHost write com.apple.controlcenter Battery -int 3
defaults -currentHost write com.apple.controlcenter BatteryShowPercentage -bool true

# ── Finder ────────────────────────────────────────────────────────────────────
defaults write com.apple.finder AppleShowAllFiles -bool true
defaults write com.apple.finder ShowPathbar -bool true
defaults write com.apple.finder ShowStatusBar -bool true
defaults write com.apple.finder _FXSortFoldersFirst -bool true
defaults write com.apple.finder FXDefaultSearchScope -string "SCcf"

# New windows open to ~/Downloads
defaults write com.apple.finder NewWindowTarget -string "PfLo"
defaults write com.apple.finder NewWindowTargetPath -string "file:///$HOME/Downloads"

# No .DS_Store on network/USB volumes
defaults write com.apple.desktopservices DSDontWriteNetworkStores -bool true
defaults write com.apple.desktopservices DSDontWriteUSBStores -bool true

# ── Screenshots ───────────────────────────────────────────────────────────────
# Copy to clipboard instead of saving a file (Cmd+Shift+5 options can still override)
defaults write com.apple.screencapture target -string "clipboard"
# Newer macOS reads per-mode keys, which override `target`
defaults write com.apple.screencapture target-screenshot -string "clipboard"

# ── Locale & Language ─────────────────────────────────────────────────────────
defaults write NSGlobalDomain AppleLocale -string en_US
defaults write NSGlobalDomain AppleLanguages -array "en-US" "fa-IR"

# ── Login ─────────────────────────────────────────────────────────────────────
# Suppress "Last login" message in new terminal windows
touch ~/.hushlogin

# ── Appearance & units ────────────────────────────────────────────────────────
defaults write NSGlobalDomain AppleMiniaturizeOnDoubleClick -bool false
defaults write NSGlobalDomain AppleICUForce24HourTime -bool true
defaults write NSGlobalDomain AppleMeasurementUnits -string "Centimeters"
defaults write NSGlobalDomain AppleMetricUnits -bool true
defaults write NSGlobalDomain AppleTemperatureUnit -string "Celsius"

# ── Keyboard & pointer ────────────────────────────────────────────────────────
# F1–F12 act as standard function keys
defaults write NSGlobalDomain com.apple.keyboard.fnState -bool true
defaults write NSGlobalDomain com.apple.mouse.scaling -float 2
defaults write com.apple.AppleMultitouchMouse MouseButtonMode -string "TwoButton"
defaults write com.apple.driver.AppleBluetoothMultitouch.mouse MouseButtonMode -string "TwoButton"

# ── Dock magnification & window tiling ────────────────────────────────────────
defaults write com.apple.dock magnification -bool true
defaults write com.apple.dock largesize -int 68
defaults write com.apple.WindowManager EnableTiledWindowMargins -bool false

# ── Finder: list view, auto-empty Trash after 30 days ─────────────────────────
defaults write com.apple.finder FXPreferredViewStyle -string "Nlsv"
defaults write com.apple.finder FXRemoveOldTrashItems -bool true

# ── Restart affected applications ─────────────────────────────────────────────
killall cfprefsd 2>/dev/null || true
killall Finder 2>/dev/null || true
killall Dock 2>/dev/null || true
killall SystemUIServer 2>/dev/null || true
killall TextInputMenuAgent 2>/dev/null || true

ok "macOS defaults applied"

if ! command_exists brew; then
  printf "  Install Homebrew now? [y/N] "
  read -r _brew_reply
  if [[ "$_brew_reply" =~ ^[Yy]$ ]]; then
    cmd_install brew
  fi
fi
