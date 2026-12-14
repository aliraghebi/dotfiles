#!/usr/bin/env bash

# Set Chrome as default browser
if is_macos; then
  if command_exists defaultbrowser; then
    info "Setting Chrome as default browser"
    defaultbrowser chrome
    ok "Chrome set as default browser"
  else
    warn "defaultbrowser not found, skipping default browser setup"
  fi
else
  if command_exists xdg-settings; then
    info "Setting Chrome as default browser"
    xdg-settings set default-web-browser google-chrome.desktop
    ok "Chrome set as default browser"
  else
    warn "xdg-settings not found, skipping default browser setup"
  fi
fi
