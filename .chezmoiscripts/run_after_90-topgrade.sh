#!/bin/sh
# The package half of `chezmoi update`, and its last step: once the pulled
# dotfiles and externals are applied, upgrade the machine with topgrade
# (~/.config/topgrade.toml: omarchy update on Omarchy, pacman on Arch, apt on
# Ubuntu, brew on macOS, then the tool updaters). Only for `chezmoi update`;
# `chezmoi apply` skips it.
#
# topgrade runs every step even when one fails (ask_retry = false) and prints
# a summary of each step's result; this then says whether all of them passed.
# A failed step makes `chezmoi update` exit 1 after everything else ran.
set -u
[ "${CHEZMOI_COMMAND:-}" = update ] || exit 0

if ! command -v topgrade >/dev/null 2>&1; then
    echo "warning: topgrade is not installed; packages not upgraded" >&2
    exit 0
fi
# topgrade asks for sudo, pacman's confirmations, and to read a new major
# version's breaking changes: it needs a terminal.
if ! (: </dev/tty) 2>/dev/null; then
    echo "warning: no terminal; run topgrade to upgrade packages" >&2
    exit 0
fi

topgrade </dev/tty
status=$?
if [ "$status" -eq 0 ]; then
    echo "chezmoi update: topgrade finished, every step OK"
else
    echo "chezmoi update: topgrade finished with failed steps (exit $status); see its summary above" >&2
fi
exit "$status"
