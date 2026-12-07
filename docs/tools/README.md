# Tools

CLI and TUI tools the repo installs and configures, with the settings applied to each.

This section covers the command-line and terminal-UI tools outside the shell and terminal sections. Every tool here is universal: it is installed on Arch, macOS and Ubuntu alike, with a few per-OS gaps noted on the tool's page (see [Installation](../installation.md#what-differs-per-os)). Omarchy-only pieces (Hyprland, Waybar, fonts and default apps) are documented in the [desktop layer](https://prad.codes/env/omarchy-desktop/src/branch/main/docs/README.md).

Packages come from `.chezmoidata/packages.yaml` and are installed by `run_onchange_before_10-packages.sh.tmpl` (pacman plus yay for the AUR on Arch, Homebrew on macOS, apt on Ubuntu, with mise for tools apt lacks). See [chezmoi scripts](../chezmoi/scripts.md).

## Configured tools

| Page | Tool | Source in repo | Theme |
| --- | --- | --- | --- |
| [Git](git.md) | git, delta, diffnav, git-split-diffs | `dot_gitconfig.tmpl` | delta colors hand-tuned (dark) |
| [GitHub CLI](github-cli.md) | gh, gh extensions, gh-dash | `dot_config/gh/`, `dot_config/gh-dash/` | gh-dash defaults |
| [Neovim](neovim.md) | nvim (AstroNvim) | external repo via `.chezmoiexternal.toml` | managed in the nvim repo |
| [Yazi](yazi.md) | yazi file manager | `dot_config/yazi/` | yazi's built-in theme (cyberdream, cherry-blossom, ii-auto flavors shipped, none selected) |
| [Lazygit](lazygit.md) | lazygit | `dot_config/lazygit/` | cyberdream colors (ii theme file shipped) |
| [Lazydocker](lazydocker.md) | lazydocker | `dot_config/lazydocker/config.yml` | cyberdream colors |
| [bat](bat.md) | bat | `dot_config/bat/` | cyberdream tmTheme |
| [Topgrade](topgrade.md) | topgrade | `dot_config/topgrade.toml.tmpl` | n/a |
| [television](television.md) | tv fuzzy picker, custom cables | `dot_config/television/` | `cyberdream-transparent` |
| [workmux](workmux.md) | worktree + tmux session per agent | `dot_config/workmux/config.yaml` | n/a (palette: cyberdream) |
| [LeetCode](leetcode.md) | leetcode CLI | none (`~/.leetcode` is local, untracked) | n/a |
| [SSH](ssh.md) | ssh | `private_dot_ssh/encrypted_private_config.age` | n/a |
| [GPG](gpg.md) | gpg | `private_dot_gnupg/` (age-encrypted), `.chezmoiscripts/run_onchange_after_40-gpg-import.sh` | n/a |

- [Git](git.md): Identity from chezmoi data, diff pagers, gh credential helper.
- [Yazi](yazi.md): Keymap, plugins, bookmarks, and the Neovim bridge.
- [Lazygit](lazygit.md): GUI options, delta renderer, custom gh commands.
- [GitHub CLI](github-cli.md): Aliases, extensions, and the gh-dash dashboard.

## Other packaged CLI tools

These packages are declared in `.chezmoidata/packages.yaml` but have no config file in the repo. The "Wired in" column lists where the repo actually uses them.

| Tool | Role | Wired in |
| --- | --- | --- |
| `fzf` | Fuzzy finder | `FZF_DEFAULT_OPTS` in `dot_config/fish/conf.d/10-env.fish` (rounded border, cyberdream colors: highlight `#5ef1ff`, pointer `#ffaecf`, marker `#5eff6c`). Used by `~/.local/bin` scripts (`gtm`, `mandible-pick`), the desktop layer's `cp-appid`, and as `fuzzy_cmd` of the yazi bunny plugin. The shell pickers (`gho`, `pj`, <kbd>ctrl-e</kbd>) use [television](television.md). |
| `fd` | File finder | `cp-appid` (desktop layer). |
| `ripgrep` | Content search | `cp-appid` (desktop layer), Neovim. |
| `zoxide` | Frecency `cd` | `zoxide init fish` in `conf.d/40-tools.fish`; the `cd` function in fish/bash/zsh falls back to `zoxide query` when the argument is not a directory, and `ghg-clone` registers new clones. |
| `jq` | JSON processor | `gtm`, fish's pnpm helpers, the tmux-palette scripts. |
| `btop` | Resource monitor | On Omarchy, the desktop layer's Waybar modules launch it on click (`omarchy-launch-or-focus-tui btop`); kitty tab bar shows an icon for it. |
| `gum` | Shell prompts and pickers | `ghn` (host and org pickers), `gtm`, `ai`, fish's pnpm helpers. |
| `unzip` | Archive extraction | Mason (Neovim) unpacks language servers with it. |
| `ttf-victor-mono-nerd` / `font-victor-mono-nerd-font` | Nerd Font | Terminal font. See [Terminal](../terminal/README.md). |
| `mandible`, `tmux-expose`, `livediff`, `cargo-binstall`, `cargo-update` | Declared under `packages.shared.cargo` | Installed by [`15-tools`](../chezmoi/scripts.md#15-tools) with `cargo binstall` (prebuilt binaries where available), after rustup and cargo-binstall when missing; topgrade's cargo step upgrades them (`cargo install-update -a`). `mandible` backs the tmux-palette "mandible" item via `~/.local/bin/mandible-pick`; `tmux-expose` is the session exposé on tmux `prefix E`; `livediff` is lazygit's livediff command. |
| `systemctl-tui`, `cloudflared`, `ytunnel`, `gitframe`, `python` | tmux palette items and scripts | [tmux palette](../terminal/tmux.md#command-palette) items **systemctl-tui** (Linux only; not installed on macOS), **ytunnel** (cargo crate; runs its tunnels with `cloudflared`), **gitframe** (mise `github:hiroaqii/gitframe`), and `atuin-pick` (`python` on Arch, `python3` on Ubuntu). See [packages.yaml](../chezmoi/data.md#packagesyaml). |

Tools with their own pages in other sections: [fish](../shell/fish.md), [starship](../shell/starship.md), and [atuin](../shell/atuin.md) under Shell; [tmux](../terminal/tmux.md) under Terminal. The terminals ([kitty](https://prad.codes/env/omarchy-desktop/src/branch/main/docs/kitty.md), [Ghostty](https://prad.codes/env/omarchy-desktop/src/branch/main/docs/ghostty.md)) are in the desktop layer.

> [!NOTE]
> Everything the configs here call is installed, including `eza` (the `ls` alias), `micro` (`sm`), `helix` (`hx`, Arch only), `zsh-syntax-highlighting`, yazi's preview backends and opener (`ffmpeg`, `7zip`, `poppler`, `resvg`, `imagemagick` where the OS has v7, `mpv`), and lazygit's `livediff` (a cargo crate, skipped by a `slim` install). One is not: `leaf` (a yazi opener); install it by hand if wanted. Optional television channels (docker, cargo, brew, …) need their tool too. See [Packages](../chezmoi/data.md#packagesyaml).
