# Data files

The YAML files in `.chezmoidata/`. chezmoi merges them into the template data on every run. Nothing in the directory goes to `$HOME`.

| File | Data key | Consumers |
| --- | --- | --- |
| `packages.yaml` | `.packages` | [10-packages](chezmoi-scripts.md#10-packages), [15-tools](chezmoi-scripts.md#15-tools), [20-gh-extensions](chezmoi-scripts.md#20-gh-extensions) |
| `aliases.yaml` | `.aliases` | `dot_config/shell/aliases.sh.tmpl`, `dot_config/fish/conf.d/20-aliases.fish.tmpl` |
| `skills.yaml` | `.skills` | [25-skills](chezmoi-scripts.md#25-skills), [`skills-sync`](scripts.md#skills-sync) |
| `user.yaml` | `.name`, `.email`, `.hosts` | `dot_gitconfig.tmpl`, `.chezmoitemplates/host-accent` |
| `externals.yaml` | `.privateExternals` | `.chezmoiignore.tmpl`, [05-externals](chezmoi-scripts.md#05-externals), init step 3 |

Other template data: `.chezmoi.os`, `.chezmoi.osRelease` (built in), and `.install` and `.replace` from the [config file](init.md#config-file).

## packages.yaml

The install manifest. It holds every tool that this repo configures, and every binary that its configs call (aliases, key bindings, palette items, openers, install scripts). `chezmoi apply` installs all of it. The `slim` [Install choice](init.md#install) skips `packages.shared.cargo`. Desktop-only packages belong to the desktop layer.

### packages.tools

One flow map per package, for example `{arch: fd, brew: fd, mise: fd}`. A missing key means that the OS does not get the tool.

| Key | OS | Installed by |
| --- | --- | --- |
| `arch` | Arch | pacman, only names that no installed package provides (`pacman -T`) |
| `aur` | Arch | `yay` or `paru` (`yay` bootstrapped if neither exists) |
| `brew` | macOS | `brew install` |
| `cask` | macOS | `brew install --cask` |
| `apt` | Ubuntu | `apt-get install` |
| `mise` | Ubuntu, when the entry has no `apt` | `mise use -g <spec>` in [15-tools](chezmoi-scripts.md#15-tools). A registry name or a backend spec such as `aqua:owner/repo`. |

Per-OS deviations, by group (the comments in `packages.yaml`):

| Group | Tools | Deviations |
| --- | --- | --- |
| Install scripts | `git`, `curl`, `base-devel` / `build-essential`, `jq`, `mise`, `gum`, `gnupg`, `pass` | macOS has curl. Ubuntu gets mise from `https://mise.run`, and gum through mise. gum is required: `chezmoi update` asks with it before topgrade. `pass` uses the GPG key that `gnupg` holds. |
| omp credentials | `gnome-keyring`, `libsecret` / `libsecret-1-0`, `dbus-user-session`, `sqlite` / `sqlite3` | Linux only, except sqlite (macOS ships `sqlite3`; the Keychain holds omp's key). `gnome-keyring` is the Secret Service for omp's credential key; [42-omp-auth](chezmoi-scripts.md#42-omp-auth) gives a server a login keyring. `dbus-user-session` (Ubuntu) provides the session bus over ssh; Arch has systemd's user bus. |
| Shells | `fish`, `starship`, `zoxide`, `eza` | Ubuntu: fish from `ppa:fish-shell/release-4` (noble has 3.7); starship through mise. zsh is not installed. atuin is not in the manifest: its own installer, in [15-tools](chezmoi-scripts.md#15-tools). |
| Editor and multiplexer | `neovim`, `tmux`, Victor Mono Nerd Font | Ubuntu: neovim (`aqua:neovim/neovim`) and tmux (`tmux/tmux-builds`) through mise, because noble's tmux 3.4 rejects `extended-keys-format`. The package's tmux is the fallback behind the [44-tmux-images](chezmoi-scripts.md#44-tmux-images) build. Font: see [Platforms](platforms.md#per-os-differences). |
| tmux build (44-tmux-images) | `autoconf`, `automake`, `pkgconf` / `pkg-config`, `bison`, `libevent`, `ncurses`, `zlib`, `libpng`, `utf8proc` | Ubuntu: the `-dev` packages (`libevent-dev`, `libncurses-dev`, `zlib1g-dev`, `libpng-dev`). macOS: no `bison` or `zlib` (the Xcode tools and SDK have them); `utf8proc` only there, where configure requires it. |
| Neovim and tmux helpers | `ripgrep`, `fd`, `fzf`, `unzip`, `bat`, `lazygit`, `lazydocker`, `yazi`, `btop`, `onefetch` | Ubuntu: apt for `ripgrep`, `unzip`, `btop`; mise for the rest (apt's fzf 0.44 is older than the 0.60 that `pick` needs; apt renames `fd` and `bat`). |
| yazi previewers and opener | `ffmpeg`, `7zip`, `poppler`, `resvg`, `imagemagick`, `mpv` | Homebrew: `sevenzip`. apt: `poppler-utils`. Ubuntu: `resvg` through mise; no `imagemagick`. |
| tmux palette | `python` / `python3` | Runs `atuin-pick`. macOS uses the `python3` of the Xcode tools. |
| Git and forges | `github-cli`, `git-delta`, `gitea-cli` | `github-cli` is `gh` on Homebrew and mise. `gitea-cli` (`gt`) is on pacman and Homebrew only. |
| chezmoi update | `topgrade`, `fastfetch` (its post-command) | topgrade: AUR on Arch, Homebrew on macOS, mise on Ubuntu; fastfetch: pacman, Homebrew, mise (`aqua:fastfetch-cli/fastfetch`) on Ubuntu |
| omp MCP servers | `fff-mcp` | AUR `fff-mcp-bin` on Arch; Homebrew tap formula `dmtrkovalenko/fff/fff-mcp` on macOS; mise `github:dmtrKovalenko/fff[matching=fff-mcp,bin=fff-mcp]` on Ubuntu (the release also ships libraries, so `matching` picks the server binary). |

Not in the manifest: `leaf` (a yazi opener), `git-split-diffs` (the git `core.pager`), `suvadu`, zsh and `zsh-syntax-highlighting`, the leetcode CLI, `gh enhance`.

### packages.shared

| Key | Contents | Installed by |
| --- | --- | --- |
| `gh_extensions` | `davidraviv/gh-clean-branches`, `prdlk/gh-commit`, `dlvhdr/gh-dash` | [20-gh-extensions](chezmoi-scripts.md#20-gh-extensions) |
| `cargo` | `cargo-binstall`, `cargo-update` (topgrade's cargo step), `tmux-expose` (tmux `prefix E`) | [15-tools](chezmoi-scripts.md#15-tools); skipped by `slim` |
| `mise` | `ghq`, `bun`, `node`, `uv`, `github:can1357/oh-my-pi` (omp), `workmux` | [15-tools](chezmoi-scripts.md#15-tools); `mise upgrade` updates them |

| mise tool | Used by |
| --- | --- |
| `ghq` | `gho`, `pick ghq-repos`, nvim's project picker |
| `bun` | tmux-palette-plugin |
| `node` | `npx` for `skills-sync`, Neovim's mermaid validator |
| `uv` | `pj` Python tasks |
| omp | Installed as `omp` from GitHub releases; it is not in the mise registry |
| `workmux` | [workmux](workmux.md) |

## aliases.yaml

The aliases for all shells: a list of sections, each with `{ name, cmd }` items.

```yaml
aliases:
  - section: "Editors / file managers"
    items:
      - { name: "e", cmd: "nvim" }
```

Two templates render it:

| Template | Target | Form |
| --- | --- | --- |
| `dot_config/shell/aliases.sh.tmpl` | `~/.config/shell/aliases.sh` (bash, zsh) | `# <section>`, then `alias <name>='<cmd>'` |
| `dot_config/fish/conf.d/20-aliases.fish.tmpl` | `~/.config/fish/conf.d/20-aliases.fish` | `function <name> --wraps '<cmd>' --description 'alias <name> <cmd>'; <cmd> $argv; end` |

Both targets are rendered files. Edit the YAML, not the output. The full alias list is in [Aliases](aliases.md).

## skills.yaml

```yaml
skills:
  cli: skills@1.7.0                 # pinned CLI, run as npx -y <cli>
  agents: [universal, claude-code]  # install targets
  source: prdlk/skills              # every skill in this repo is installed
```

| Key | Meaning |
| --- | --- |
| `cli` | npm spec of the Skills CLI |
| `agents` | `-a` targets: `universal` is `~/.agents/skills`, `claude-code` is `~/.claude/skills` |
| `source` | Any value that `skills add` accepts. `prdlk/skills` follows the default branch; `https://github.com/prdlk/skills/tree/<ref>` pins a ref. |

## user.yaml

| Key | Use |
| --- | --- |
| `name`, `email` | `[user]` in `~/.gitconfig` |
| `hosts` | Short hostname (up to the first dot) → accent colour `"#rrggbb"`. Pinned hosts: goliath, david, prad-codes / srv748236, rsshub / srv933705, srv669808, srv751718, srv910053, each by ssh alias and by hostname. |

`.chezmoitemplates/host-accent` returns the accent of a host: its `hosts` entry, else a cyberdream accent that is not blue, selected by `cksum` of the short name. It renders the pinned hosts in [`host-accent`](scripts.md#host-accent) and the colors of the ssh prompt in [Starship](starship.md). `.chezmoitemplates/host-mix` mixes a color into cyberdream's background `#16181a` with the arithmetic `host-accent` uses for the plate (20%) and glass (14%). Blue (`#5ea1ff`) is the local accent.

## externals.yaml

`privateExternals`: target paths of private externals. At the moment, the list is empty (`[]`). See [Private externals](externals.md#private-externals).
