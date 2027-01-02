#!/bin/sh
# tmux with images: the Kitty graphics protocol and sixel in panes (mdd/mddog,
# yazi) exist only in tmux master, and only when built with --enable-images.
# No package ships that: Arch's tmux, Homebrew's bottle and tmux-builds'
# releases and master previews are all built without it. This builds the
# ~/.local/src/tmux checkout (an external; `chezmoi update` pulls it) into
# ~/.local, which is ahead of the package's tmux on PATH (fish's 00-path,
# ghostty-tmux, ssh-tmux, tmux.conf's server PATH). The package stays
# installed as the fallback.
# Runs after every apply; it only reads one commit id (and runs `tmux -V`)
# when the build is current. A binary that no longer starts (a Homebrew
# library it links was removed) is rebuilt. A failed build keeps the
# previous ~/.local/bin/tmux (or the package's) and exits 0 with the end of
# the build log: tmux still works, without images.
set -u

src=$HOME/.local/src/tmux
prefix=$HOME/.local
stamp=$prefix/share/tmux-images.rev
[ -d "$src/.git" ] || exit 0
rev=$(git -C "$src" rev-parse HEAD) || exit 0
[ "$(cat "$stamp" 2>/dev/null)" = "$rev" ] && "$prefix/bin/tmux" -V >/dev/null 2>&1 && exit 0

# macOS: Homebrew's pkgconf, autoconf and libraries (not on a bare PATH).
for brew in /opt/homebrew/bin/brew /usr/local/bin/brew; do
    [ -x "$brew" ] && { eval "$("$brew" shellenv)"; break; }
done

build=$(mktemp -d)
trap 'rm -rf "$build"' EXIT
echo "tmux-images: building tmux master $(git -C "$src" rev-parse --short HEAD) with --enable-images"
# A copy of the commit, not the checkout: autogen and configure would leave
# generated files in it.
if git -C "$src" archive HEAD | tar -x -C "$build" && (
    cd "$build" &&
        sh autogen.sh &&
        ./configure --prefix="$prefix" --enable-images &&
        make -j"$(getconf _NPROCESSORS_ONLN 2>/dev/null || echo 2)" &&
        make install
) >"$build/build.log" 2>&1; then
    mkdir -p "${stamp%/*}"
    printf '%s\n' "$rev" >"$stamp"
    echo "tmux-images: installed $("$prefix/bin/tmux" -V) in $prefix/bin; running tmux servers keep their binary until \`tmux kill-server\`"
else
    tail -n 20 "$build/build.log" >&2
    echo "warning: tmux-images: build failed; the installed tmux is unchanged" >&2
fi
exit 0
