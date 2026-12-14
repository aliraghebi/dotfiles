#!/usr/bin/env bash
APP_OS="macos"
APP_BINARY=""
APP_DESCRIPTION="IntelliJ IDEA Ultimate + editor/UI/keymap settings"
# JetBrains config dirs are versioned; bump INTELLIJ_IDEA_CONFIG_DIR on a major IDE upgrade.
# custom-splash.xml hardcodes the version in imagePath — update it too on a bump.
# Only non-sensitive files are linked — licenses, SSL certs, DB connections stay local.
INTELLIJ_IDEA_CONFIG_DIR="~/Library/Application Support/JetBrains/IntelliJIdea2026.3"
APP_DEPS=("brew")
APP_CONFIGS=(
  "config/options/editor.xml : $INTELLIJ_IDEA_CONFIG_DIR/options/editor.xml"
  "config/options/ide.general.xml : $INTELLIJ_IDEA_CONFIG_DIR/options/ide.general.xml"
  "config/options/ui.lnf.xml : $INTELLIJ_IDEA_CONFIG_DIR/options/ui.lnf.xml"
  "config/options/laf.xml : $INTELLIJ_IDEA_CONFIG_DIR/options/laf.xml"
  "config/options/colors.scheme.xml : $INTELLIJ_IDEA_CONFIG_DIR/options/colors.scheme.xml"
  "config/options/editor-font.xml : $INTELLIJ_IDEA_CONFIG_DIR/options/editor-font.xml"
  "config/options/console-font.xml : $INTELLIJ_IDEA_CONFIG_DIR/options/console-font.xml"
  "config/options/terminal-font.xml : $INTELLIJ_IDEA_CONFIG_DIR/options/terminal-font.xml"
  "config/options/custom-splash.xml : $INTELLIJ_IDEA_CONFIG_DIR/options/custom-splash.xml"
  "config/splash.png : $INTELLIJ_IDEA_CONFIG_DIR/splash.png"
  "config/keymaps/IntelliJ IDEA Classic copy.xml : $INTELLIJ_IDEA_CONFIG_DIR/keymaps/IntelliJ IDEA Classic copy.xml"
  "config/keymaps/macOS copy.xml : $INTELLIJ_IDEA_CONFIG_DIR/keymaps/macOS copy.xml"
  "config/codestyles/Default.xml : $INTELLIJ_IDEA_CONFIG_DIR/codestyles/Default.xml"
)
