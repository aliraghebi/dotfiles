#!/usr/bin/env bash
# PECL edits php.ini on install, so it must undo that itself; deleting the
# .so alone would leave a dangling extension line. Best-effort: nothing to do
# when it was never installed.
command_exists pecl && pecl uninstall redis || true
