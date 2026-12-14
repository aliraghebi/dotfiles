#!/usr/bin/env bash
APP_OS="macos,linux"
APP_BINARY="just"
APP_DESCRIPTION="just — command runner for project-specific recipes"
APP_DEPS=("brew")
# Recipes live in each project's justfile — nothing global to link.
APP_CONFIGS=()
