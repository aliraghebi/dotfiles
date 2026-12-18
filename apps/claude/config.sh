#!/usr/bin/env bash
set -euo pipefail

# RTK.md is generated globally by rtk, not linked from this repo.
if command_exists rtk; then
  info "Generating global RTK.md via rtk init"
  rtk init -g
  ok "RTK.md generated"
else
  warn "rtk not found, skipping RTK.md generation"
fi

# User config (settings, agents, skills, instructions) lives in a private repo checked out in ~/.claude.
if [[ ! -d "$HOME/.claude/.git" ]]; then
  info "Checking out claude-config into ~/.claude"
  mkdir -p "$HOME/.claude"
  git -C "$HOME/.claude" init -q -b main
  git -C "$HOME/.claude" remote add origin git@github.com:aliraghebi/claude-config.git
  git -C "$HOME/.claude" fetch -q origin main \
    && git -C "$HOME/.claude" checkout -q -B main origin/main \
    || warn "claude-config checkout failed (existing files conflict or no access) — resolve manually in ~/.claude"
fi
git -C "$HOME/.claude" config core.hooksPath hooks

# CodeGraph MCP server: its file watcher keeps project indexes in sync with edits.
# Runs after the claude-config checkout because it also adds a hook to ~/.claude/settings.json.
if command_exists codegraph; then
  info "Registering CodeGraph MCP server for Claude Code"
  codegraph install --yes --target claude --location global --no-permissions </dev/null
  ok "CodeGraph MCP server registered"
else
  warn "codegraph not found, skipping MCP server registration"
fi
