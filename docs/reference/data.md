# Data files

The YAML files in `.chezmoidata/`. chezmoi merges them into the template data on every run. Nothing in the directory goes to `$HOME`.

| File | Data key | Consumers |
| --- | --- | --- |
| `packages.yaml` | `.packages` | [10-packages](chezmoi-scripts.md#10-packages), [15-tools](chezmoi-scripts.md#15-tools), `dot_config/mise/conf.d/dotfiles.toml.tmpl`, [20-gh-extensions](chezmoi-scripts.md#20-gh-extensions) |
| `aliases.yaml` | `.aliases` | `dot_config/shell/aliases.sh.tmpl`, `dot_config/fish/conf.d/20-aliases.fish.tmpl` |
| `skills.yaml` | `.skills` | [25-skills](chezmoi-scripts.md#25-skills), [`skills-sync`](scripts.md#skills-sync) |
| `user.yaml` | `.name`, `.email`, `.hosts` | `dot_gitconfig.tmpl`, `.chezmoitemplates/host-accent` |
| `externals.yaml` | `.privateExternals` | `.chezmoiignore.tmpl`, [05-externals](chezmoi-scripts.md#05-externals), init step 3 |

Other template data: `.chezmoi.os`, `.chezmoi.osRelease` (built in), and `.install` and `.replace` from the [config file](init.md#config-file).

## packages.yaml

The install manifest. It holds every tool that this repo configures, and every binary that its configs call (aliases, key bindings, palette items, openers, install scripts). `chezmoi apply` installs all of it. The `slim` [Install choice](init.md#install) skips the `packages.mise` entries with `full: true`. Desktop-only packages belong to the desktop layer.

mise installs every CLI tool it can, on every OS (`packages.mise`). The OS package manager installs the rest (`packages.tools`).

### packages.mise

One flow map per tool, for example `{tool: resvg, os: [linux/x64, macos], replaces: {brew: resvg}}`. `dot_config/mise/conf.d/dotfiles.toml.tmpl` renders the list into `~/.config/mise/conf.d/dotfiles.toml`, every tool at `"latest"`. [15-tools](chezmoi-scripts.md#15-tools) runs `mise install`; topgrade's `mise` step (`mise up` in `omarchy update` on Omarchy) upgrades them. See [topgrade](topgrade.md#steps).

| Key | Meaning |
| --- | --- |
| `tool` | Registry name (`mise registry <tool>`) or backend spec (`aqua:owner/repo`, `github:owner/repo`, `cargo:<crate>`). The key in the config. |
| `options` | Backend options, for example `matching` and `bin` for `github:` |
| `os` | mise's `os` list, for a tool without a build for every OS. `packages.tools` covers the other OSes. |
| `full` | `true`: full install only. `slim` skips it. |
| `replaces` | `brew` and `aur` packages that an earlier manifest installed. 15-tools removes each once mise has the tool. |

`~/.config/mise/config.toml` stays local to the machine (`mise use -g` writes it). It overrides `conf.d`, so a pin there wins over `"latest"`.

| Tools | Used by | Notes |
| --- | --- | --- |
| `gum` | `topgrade-run` confirm, script prompts | Required |
| `starship`, `zoxide`, `eza` | Shells | `eza`: Linux only; Homebrew on macOS |
| `aqua:neovim/neovim`, `tmux` | Editor and multiplexer | tmux is the fallback behind the [44-tmux-images](chezmoi-scripts.md#44-tmux-images) build (3.5+, for `extended-keys-format`) |
| `ripgrep`, `fd`, `fzf`, `bat`, `lazygit`, `lazydocker`, `yazi`, `btop`, `onefetch` | Neovim, tmux bindings and palette | `pick` needs fzf 0.60+. `btop`: Linux only; Homebrew on macOS. `onefetch`: Linux x64 and macOS |
| `resvg` | yazi's SVG previewer | Linux x64 and macOS |
| `gh`, `delta` | gitconfig pagers, lazygit, `ghn`, `gtm` | |
| `topgrade`, `fastfetch` | `chezmoi update` (fastfetch: its post-command) | |
| `github:dmtrKovalenko/fff` | omp's fff MCP server | `matching` and `bin` = `fff-mcp`: the release also ships libraries |
| `ghq` | `gho`, `pick ghq-repos`, nvim's project picker | |
| `bun` | tmux-palette-plugin | |
| `node` | `npx` for `skills-sync`, Neovim's mermaid validator | |
| `uv` | `pj` Python tasks | |
| `github:can1357/oh-my-pi` | [omp](omp.md) | Not in the mise registry |
| `workmux` | [workmux](workmux.md) | |
| `cargo-binstall`, `cargo:tmux-expose` | tmux `prefix E` | `full: true`. Built with rustup's cargo; mise uses cargo-binstall for crates with prebuilt binaries |

On Arch, Omarchy's own pacman copies of these tools stay installed.

### packages.tools

What mise does not install: system libraries, build tools, the fish login shell, fonts, macOS casks, and what the install scripts need before mise runs. One flow map per package, for example `{arch: jq, brew: jq, apt: jq}`. A missing key means that the OS does not get it.

| Key | OS | Installed by |
| --- | --- | --- |
| `arch` | Arch | pacman, only names that no installed package provides (`pacman -T`) |
| `aur` | Arch | `yay` or `paru` (`yay` bootstrapped if neither exists) |
| `brew` | macOS | `brew install` |
| `cask` | macOS | `brew install --cask` |
| `apt` | Ubuntu | `apt-get install` |

Per-OS deviations, by group (the comments in `packages.yaml`):

| Group | Tools | Deviations |
| --- | --- | --- |
| Install scripts | `git`, `curl`, `base-devel` / `build-essential`, `jq`, `mise`, `gnupg`, `pass` | macOS has curl. mise: pacman and Homebrew; Ubuntu gets it from `https://mise.run` in [15-tools](chezmoi-scripts.md#15-tools). `pass` uses the GPG key that `gnupg` holds. |
| omp credentials | `gnome-keyring`, `libsecret` / `libsecret-1-0`, `dbus-user-session`, `sqlite` / `sqlite3` | Linux only, except sqlite (macOS ships `sqlite3`; the Keychain holds omp's key). `gnome-keyring` is the Secret Service for omp's credential key; [42-omp-auth](chezmoi-scripts.md#42-omp-auth) gives a server a login keyring. `dbus-user-session` (Ubuntu) provides the session bus over ssh; Arch has systemd's user bus. |
| Shells | `fish`, `eza` (macOS) | Ubuntu: fish from `ppa:fish-shell/release-4` (noble has 3.7). zsh is not installed. atuin is not in the manifest: its own installer, in [15-tools](chezmoi-scripts.md#15-tools). |
| tmux build (44-tmux-images) | `autoconf`, `automake`, `pkgconf` / `pkg-config`, `bison`, `libevent`, `ncurses`, `zlib`, `libpng`, `utf8proc`, `jemalloc` | Ubuntu: the `-dev` packages (`libevent-dev`, `libncurses-dev`, `zlib1g-dev`, `libpng-dev`). macOS: no `bison` or `zlib` (the Xcode tools and SDK have them); `utf8proc` and `jemalloc` only there, where configure requires them. |
| macOS apps | `ghostty`, `omniwm`, `raycast`, `brave-origin` | Casks. Arch gets Ghostty from the desktop layer. |
| Font, Mason | Victor Mono Nerd Font, `unzip` | Font: see [Platforms](platforms.md#per-os-differences). macOS ships unzip. |
| yazi previewers and opener | `ffmpeg`, `7zip`, `poppler`, `imagemagick`, `mpv`, `udiskie` | Homebrew: `sevenzip`. apt: `poppler-utils`; no `imagemagick` (noble ships 6). `udiskie`: Linux only. |
| Monitor | `btop` (macOS) | btop ships Linux builds only |
| tmux palette | `python` / `python3` | Runs `atuin-pick`. macOS uses the `python3` of the Xcode tools. |
| Git and forges | `gitea-cli` | `gt`: pacman and Homebrew only |

Not in the manifest: `leaf` (a yazi opener), `git-split-diffs` (the git `core.pager`), `suvadu`, zsh and `zsh-syntax-highlighting`, the leetcode CLI, `gh enhance`.

### packages.shared

| Key | Contents | Installed by |
| --- | --- | --- |
| `gh_extensions` | `davidraviv/gh-clean-branches`, `prdlk/gh-commit`, `dlvhdr/gh-dash` | [20-gh-extensions](chezmoi-scripts.md#20-gh-extensions) |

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
  source: prdlk/skills              # the marketplace of plugin groups
  groups: [core, engineering, brain, orchestration, browser, leaf, devtools, desktop]
```

| Key | Meaning |
| --- | --- |
| `cli` | npm spec of the Skills CLI |
| `agents` | `-a` targets: `universal` is `~/.agents/skills`, `claude-code` is `~/.claude/skills` |
| `source` | `owner/repo` (follows the default branch) or `https://github.com/prdlk/skills/tree/<ref>` (pins a ref). Each group installs from `<source>/plugins/<group>`. |
| `groups` | The plugin groups this machine installs, for the Skills CLI and as omp plugins `<group>@prdlk`. The repo's README lists all groups. |

## user.yaml

| Key | Use |
| --- | --- |
| `name`, `email` | `[user]` in `~/.gitconfig` |
| `hosts` | Short hostname (up to the first dot) → accent colour `"#rrggbb"`. Pinned hosts: goliath, david, prad-codes / srv748236, rsshub / srv933705, srv669808, srv751718, srv910053, each by ssh alias and by hostname. |

`.chezmoitemplates/host-accent` returns the accent of a host: its `hosts` entry, else a cyberdream accent that is not blue, selected by `cksum` of the short name. It renders the pinned hosts in [`host-accent`](scripts.md#host-accent) and the colors of the ssh prompt in [Starship](starship.md). `.chezmoitemplates/host-mix` mixes a color into Hazy Peak's background `#1f1f1f` with the arithmetic `host-accent` uses for the plate (20%) and glass (14%). The local accent is the theme's own (Hazy Peak's `#e0e0e0` off Omarchy).

## externals.yaml

`privateExternals`: target paths of private externals. At the moment, the list is empty (`[]`). See [Private externals](externals.md#private-externals).
