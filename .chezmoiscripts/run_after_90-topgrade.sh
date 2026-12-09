#!/bin/sh
# The package half of `chezmoi update`, and its last step: once the pulled
# dotfiles and externals are applied, upgrade the machine with topgrade
# (~/.config/topgrade.toml: omarchy update on Omarchy, pacman on Arch, apt on
# Ubuntu, brew on macOS, then the tool updaters). Only for `chezmoi update`;
# `chezmoi apply` skips it.
#
# topgrade runs in this terminal (~/.local/bin/topgrade-run), so `chezmoi
# update` returns when it ends. A failed topgrade step is in its summary and
# does not fail the update; Ctrl-C at the confirm does. `update` sets
# UPDATE_DEFER_TOPGRADE and starts topgrade itself once every chezmoi layer is
# applied, so its package manager never runs next to another layer's.
set -u
[ "${CHEZMOI_COMMAND:-}" = update ] || exit 0
[ -z "${UPDATE_DEFER_TOPGRADE:-}" ] || exit 0
"$HOME/.local/bin/topgrade-run"
[ $? -ne 130 ] || exit 130
