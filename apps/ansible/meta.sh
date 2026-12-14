#!/usr/bin/env bash
APP_OS="macos,linux"
APP_BINARY="ansible"
APP_DESCRIPTION="Ansible — agentless configuration management and automation"
APP_DEPS=("brew")
# Inventories and ansible.cfg live per project — nothing global to link.
APP_CONFIGS=()
