#!/bin/sh
# Bootstrap the dotfiles on a machine without chezmoi: install chezmoi into
# ~/.local/bin (official installer, curl or wget), then `chezmoi init --apply`
# this repo. With a checkout already in ~/.local/share/chezmoi, only applies
# it (never pulls). Extra arguments go to `chezmoi init`. Served at
# https://dots.prd.lk/install.sh (and /install) by the docs workflow:
#   curl -fsSL https://dots.prd.lk/install.sh | sh
#   sh -c "$(curl -fsSL https://dots.prd.lk/install.sh)" -- --promptChoice 'Install=slim'
# DOTFILES_REPO overrides the repo to clone.
set -eu

repo="${DOTFILES_REPO:-https://github.com/prdlk/dotfiles.git}"
bindir="$HOME/.local/bin"
PATH="$bindir:$PATH"
export PATH

if ! command -v chezmoi >/dev/null 2>&1; then
    if command -v curl >/dev/null 2>&1; then
        installer=$(curl -fsSL https://get.chezmoi.io)
    elif command -v wget >/dev/null 2>&1; then
        installer=$(wget -qO- https://get.chezmoi.io)
    else
        echo "install.sh: need curl or wget to install chezmoi; install the curl package first" >&2
        exit 1
    fi
    mkdir -p "$bindir"
    sh -c "$installer" -- -b "$bindir"
fi

# Piped into sh (`curl … | sh`), stdin is the script itself: chezmoi reads
# the terminal instead, so init's questions can be answered. Only chezmoi's
# stdin moves; sh keeps reading the rest of this script from the pipe.
in=/dev/stdin
if [ ! -t 0 ] && (: </dev/tty) 2>/dev/null; then
    in=/dev/tty
fi

if [ -d "$HOME/.local/share/chezmoi/.git" ]; then
    echo "install.sh: checkout exists, running: chezmoi apply"
    exec chezmoi apply <"$in"
fi
echo "install.sh: running: chezmoi init --apply $* $repo"
exec chezmoi init --apply "$@" "$repo" <"$in"
