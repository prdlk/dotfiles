# Tool initialization.

# mise. Arch's mise package ships vendor_conf.d/mise-activate.fish, which
# activates it a second time (another hook-env run) unless this is 0.
set -g MISE_FISH_AUTO_ACTIVATE 0
if command -q mise
    if set -q __MISE_SESSION __MISE_ORIG_PATH; and status is-interactive
        # Under an activated environment (the desktop session's login shell
        # exports it): only define mise's hooks, from a cached `mise activate`
        # made in a clean environment minus its PATH lines, and let hook-env
        # keep the inherited state when nothing differs (~2 ms, against ~12
        # for activate plus a forced hook-env).
        set -l deps (command -s mise) ~/.config/mise/config.toml ~/.config/mise/conf.d/*.toml /etc/mise/config.toml /etc/mise/conf.d/*.toml
        _cached_source -d$deps -x '^set -gx (PATH|__MISE_ORIG_PATH) ' -x '^__mise_env_eval --force$' \
            -- env -u __MISE_SESSION -u __MISE_DIFF -u __MISE_ORIG_PATH -u MISE_SHELL mise activate fish
        and __mise_env_eval
        or mise activate fish | source
    else if status is-interactive; or status is-login
        # Full activation: per-directory tools and [env] (login shells hand
        # their environment to the desktop session).
        mise activate fish | source
    else if not set -q __MISE_SESSION
        # Scripts started outside an activated shell: tools through the shims
        # (what `mise activate fish --shims` prints), no hook-env. Under an
        # activated shell the inherited PATH already has the tools.
        set -l data $MISE_DATA_DIR
        if test -z "$data"
            set data $HOME/.local/share/mise
            set -q XDG_DATA_HOME; and set data $XDG_DATA_HOME/mise
        end
        fish_add_path --global --move --path $data/shims
    end
end

# Everything below only matters for a prompt; scripts skip it.
status is-interactive; or return

# Material You terminal colors generated from the wallpaper (quickshell).
set -l sequences ~/.local/state/quickshell/user/generated/terminal/sequences.txt
test -f $sequences; and string collect -N <$sequences

# Init scripts are cached (functions/_cached_source.fish): no tool runs here
# unless it was upgraded or its config changed. starship is initialized in
# config.fish, atuin after fzf so its ctrl-r wins (fzf keeps ctrl-t, alt-c).
_cached_source -- fzf --fish
_cached_source -- zoxide init fish
