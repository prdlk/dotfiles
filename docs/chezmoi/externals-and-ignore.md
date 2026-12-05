# Externals and ignore rules

The git repos chezmoi clones into $HOME, the pull arguments every external uses, and every rule in .chezmoiignore.tmpl. This repo has no git submodules: fish (`dot_config/fish`), tmux and tmux-palette are plain files here.

## .chezmoiexternal.toml

Externals are content chezmoi fetches instead of storing in the repo. Every entry is a `git-repo` external: chezmoi runs `git clone` when the target directory is missing. Because they are real git checkouts, they are never symlinked into the source tree. A target that already exists without being a checkout (Omarchy's stock `~/.config/kitty`, for example) would stop the apply; [`05-externals`](scripts.md#05-externals) asks to move it aside and clones the repo in its place first.

**.chezmoiexternal.toml**

```toml
[".config/nvim"]
    type = "git-repo"
    url = "https://github.com/prdlk/nvim.git"
    [".config/nvim".pull]
        args = ["--ff-only", "--no-rebase"]

[".config/bat/syntaxes/sublime-purescript-syntax"]
    type = "git-repo"
    url = "https://github.com/tellnobody1/sublime-purescript-syntax.git"
    [".config/bat/syntaxes/sublime-purescript-syntax".pull]
        args = ["--ff-only", "--no-rebase"]

[".config/tmux/plugins/tpm"]
    type = "git-repo"
    url = "https://github.com/tmux-plugins/tpm.git"
    [".config/tmux/plugins/tpm".pull]
        args = ["--ff-only", "--no-rebase"]
```

| Target | Repo | Used by |
| --- | --- | --- |
| `~/.config/nvim` | [prdlk/nvim](https://github.com/prdlk/nvim) | Neovim config, kept in its own repo (the omp pane split, buffer bindings) |
| `~/.config/bat/syntaxes/sublime-purescript-syntax` | [tellnobody1/sublime-purescript-syntax](https://github.com/tellnobody1/sublime-purescript-syntax) | PureScript syntax for bat, compiled into bat's cache by the [bat cache scripts](scripts.md#build-bat-cache) |
| `~/.config/tmux/plugins/tpm` | [tmux-plugins/tpm](https://github.com/tmux-plugins/tpm) | tmux plugin manager, run from the bottom of `tmux.conf` ([tmux](../terminal/tmux.md)). Cloned into `~/.config/tmux/plugins/`, a directory chezmoi otherwise ignores |
| `~/.config/tmux/plugins/treemux` | [prdlk/treemux](https://github.com/prdlk/treemux) | The tree sidebar: full-height column, `@treemux-tree-width '15%'` (percent widths are this fork's) |
| `~/.config/tmux/plugins/tmux-palette-plugin` | [prdlk/tmux-palette-plugin](https://github.com/prdlk/tmux-palette-plugin) | The command palette, with the fork's custom-palette `query` item |

tmux itself is not an external: `dot_config/tmux` and `dot_config/tmux-palette` are local files in this repo, symlinked into `~/.config`. Under `~/.config/tmux/plugins/`, tpm and the two prdlk forks are externals; tpm installs the upstream plugins next to them.

### refreshPeriod

nvim, treemux and tmux-palette-plugin set `refreshPeriod = "8h"`: `chezmoi apply` fast-forwards them (`git pull --ff-only --no-rebase`) when the last pull is more than 8 hours old, so every machine (goliath included) runs the same commit, and the omp pane size, the tree width and the buffer bindings match. `--ff-only` leaves a checkout with unpushed commits where it is: commit and push there first. tpm and the bat syntax have no refreshPeriod (chezmoi's default of never): cloned on a fresh machine, then left alone.

To update now, run `chezmoi apply --refresh-externals` (`-R`).

### Pull arguments

Every git-repo external, here and in `.chezmoiexternals/`, pulls with `args = ["--ff-only", "--no-rebase"]`. `--ff-only` makes the pull fail instead of creating a merge commit when the checkout has diverged. `--no-rebase` overrides the user's `pull.rebase=true`: with that setting a plain `git pull --ff-only` refuses any checkout that has uncommitted edits, and the failure aborted the whole apply.

## .chezmoiexternals/

Per-app config repos, one file each in `.chezmoiexternals/<app>.toml`. Each is a `git-repo` external with `refreshPeriod = "168h"` and `pull.args = ["--ff-only", "--no-rebase"]`, so `chezmoi apply` fast-forwards them at most once a week. The repos hold plain config files (no chezmoi prefixes) and are not part of `chezmoi managed` contents.

**.chezmoiexternals/kitty.toml**

```toml
[".config/kitty"]
    type = "git-repo"
    url = "https://github.com/prdlk/kitty.git"
    refreshPeriod = "168h"
    [".config/kitty".pull]
        args = ["--ff-only", "--no-rebase"]
```

| File | Target | Repo |
| --- | --- | --- |
| `television.toml` | `~/.config/television` | [prdlk/television](https://github.com/prdlk/television) |
| `yazi.toml` | `~/.config/yazi` | [prdlk/yazi](https://github.com/prdlk/yazi) |
| `kitty.toml` | `~/.config/kitty` | [prdlk/kitty](https://github.com/prdlk/kitty) |
| `omp.toml` | `~/.omp` | [prdlk/omp](https://github.com/prdlk/omp) — omp agent config and the global agent instructions |

Edit these in place under `~/.config/<app>`, then commit and push from that checkout.

The Omarchy-only externals (`~/.config/omarchy`, `agent-root`, freellmapi) are declared by the [desktop layer](https://prad.codes/env/omarchy-desktop/src/branch/main/README.md#externals), not here.

## .chezmoiignore.tmpl

Patterns match target paths (relative to `$HOME`). Matching entries are neither written nor removed. Source entries that start with `.` (`.claude/`, `.gitignore`) are ignored by chezmoi without needing a rule. Two blocks are conditional:

| Condition | Ignored | Why |
| --- | --- | --- |
| `~/.config/chezmoi/key.txt` missing (master password skipped) | The target of every `encrypted_` source file: the source path from a recursive glob, minus chezmoi attribute prefixes, `dot_` → `.`, minus `.age` | apply would fail to decrypt them; see [Master password](config.md#master-password) |
| `omarchy` not on `PATH` | `.config/free-router` | The freellmapi proxy runs only on the Omarchy desktop |

`key.txt.age` (the password-encrypted age key at the source root) is always ignored.

### Repo docs

```txt
README.md
CLAUDE.md
AGENTS.md
docs
```

Files at the source root that would otherwise land in `$HOME` as `~/README.md` or `~/docs`. This covers the repo README, the agent instruction files, and these docs.

### Niri compositor hook in the fish config

```txt
.config/fish/auto-Niri.fish
```

`dot_config/fish/auto-Niri.fish` is a compositor auto-start hook for niri machines, kept from the fish repo this config came from. It is ignored on every machine.

### Runtime and plugin state inside managed trees

| Pattern | Why |
| --- | --- |
| `.config/lazygit/.omc/**` | Tool state written inside the lazygit config dir |
| `.config/tmux/plugins/**`, except `tpm`, `treemux` and `tmux-palette-plugin` | Plugins cloned by [45-tmux-plugins](scripts.md#45-tmux-plugins) (or tpm's `prefix I`); the three exceptions are the externals above |
| `.config/fish/fish_variables` | fish universal variables, rewritten by fish at runtime |
| `.config/nvim/lazy-lock.json` | lazy.nvim lockfile inside the nvim external |
| `.config/nvim/.git`, `.config/nvim/.git/**` | The external's git metadata |
| `.config/nvim/.omc/**`, `.config/nvim/.crush/**`, `.config/nvim/.understand-anything/**` | Agent tool state inside the nvim checkout |

`.gitignore` covers the source side of the same problem: `dot_config/lazygit/dot_omc` and `__pycache__/` never get committed even though symlink mode lets tools write into the source tree.

### mise

```txt
.config/mise
.config/mise/**
```

mise tool versions stay local to each machine and are not managed.

### No desktop gate

Earlier versions gated the Linux desktop layer (Hyprland, Waybar, uwsm, fontconfig, systemd units, `omarchy-*` scripts) by machine role here. That layer now lives in [env/omarchy-desktop](https://prad.codes/env/omarchy-desktop), a separate chezmoi source installed and applied on its own ([Omarchy desktop layer](../installation.md#omarchy-desktop-layer)); nothing in this repo starts it. The only machine conditions left here are the two at the top: the age key and `omarchy` on `PATH` (for free-router's encrypted env).
