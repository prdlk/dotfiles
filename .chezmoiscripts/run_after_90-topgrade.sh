#!/bin/sh
# The package half of `chezmoi update`: once the pulled dotfiles are applied,
# upgrade the machine with topgrade (~/.config/topgrade.toml: omarchy-update on
# Omarchy, pacman on Arch, brew on macOS, apt on Ubuntu, then the language
# toolchains and tools). Only for `chezmoi update`; `chezmoi apply` skips it.
set -eu
[ "${CHEZMOI_COMMAND:-}" = update ] || exit 0

if ! command -v topgrade >/dev/null 2>&1; then
    echo "warning: topgrade is not installed; packages not upgraded" >&2
    exit 0
fi
# topgrade asks for sudo, what to do after a failed step, and to read a new
# major version's breaking changes: it needs a terminal.
if ! (: </dev/tty) 2>/dev/null; then
    echo "warning: no terminal; run topgrade to upgrade packages" >&2
    exit 0
fi
exec topgrade </dev/tty
