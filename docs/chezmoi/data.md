# Packages and aliases

The .chezmoidata YAML files that declare every installed package and every shared shell alias, and how they render.

Files in `.chezmoidata/` are merged into chezmoi's template data on every run. Nothing in the directory is written to `$HOME`; the data only reaches the machine through templates and scripts.

| File | Data key | Consumed by |
| --- | --- | --- |
| `.chezmoidata/packages.yaml` | `.packages` | [`run_onchange_before_10-packages.sh.tmpl`](scripts.md#10-packages), [`run_onchange_after_15-tools.sh.tmpl`](scripts.md#15-tools), [`run_onchange_after_20-gh-extensions.sh.tmpl`](scripts.md#20-gh-extensions) |
| `.chezmoidata/aliases.yaml` | `.aliases` | `dot_config/shell/aliases.sh.tmpl` (bash and zsh) |
| `.chezmoidata/skills.yaml` | `.skills` | [`run_onchange_after_25-skills.sh.tmpl`](scripts.md#25-skills) |
| `.chezmoidata/user.yaml` | `.name`, `.email`, `.hosts` | `dot_gitconfig.tmpl` (git identity; one user, so not prompted); `.chezmoitemplates/host-accent` (host accents, see [user.yaml](#useryaml)) |

## packages.yaml

`packages.tools` is one list with an entry per package saying how each OS gets it, plus a `shared` block that is the same on every OS. Everything in it is installed, except that a `slim` install (`chezmoi init`'s Install choice) skips the cargo crates; there is no per-package picker. The install scripts render their lists from the manifest, so a manifest edit re-runs them on the next `chezmoi apply`. Installs are idempotent (`pacman --needed`, only missing Homebrew formulae, `apt-get install`). Desktop-only packages (Wayland utilities, GUI apps) are not here; they belong to [env/omarchy-desktop](https://prad.codes/env/omarchy-desktop).

The manifest covers every tool this repo configures and everything its configs call from aliases, key bindings, palette items and openers (`eza` for `ls`, `micro` for `sm`, `helix` for `hx`, `zsh-syntax-highlighting`, yazi's previewers and `mpv`, lazygit's `livediff`), plus what the install scripts themselves use. When a config starts calling a new binary, it is declared in the same change. Optional extras a config only offers (television channels for docker, cargo, brew, …) are not listed; nor is `leaf` (a yazi opener). The terminals (Ghostty, kitty) are in the desktop layer's manifest.

### Tools

Each `packages.tools` entry is a flow map, for example `{arch: fd, brew: fd, mise: fd}`. A key left out means the tool is not installed on that OS.

| Key | Used on | Installed by |
| --- | --- | --- |
| `arch` | Arch | pacman, only names no installed package provides (`pacman -T`) |
| `aur` | Arch | `yay` or `paru` (`yay` bootstrapped if neither exists) |
| `brew` | macOS | `brew install` (formula) |
| `cask` | macOS | `brew install --cask` |
| `apt` | Ubuntu | `apt-get install` |
| `mise` | Ubuntu, when the entry has no `apt` | `mise use -g <spec>` in [15-tools](scripts.md#15-tools); a registry short name or a backend spec such as `aqua:owner/repo` |

`mise` is the Ubuntu fallback for tools apt lacks, ships years behind, or installs under another binary name (`batcat`, `fdfind`). Names were verified against pacman and the AUR, formulae.brew.sh and Ubuntu 24.04 (noble).

### Per-OS install keys

The groups below follow the comments in `packages.yaml`. Deviations by OS:

| Group | Tools | Differences |
| --- | --- | --- |
| Install scripts | `git`, `curl`, `base-devel` / `build-essential`, `jq`, `mise` | macOS ships curl; the Xcode command line tools come with Homebrew. `mise` on Ubuntu is installed by [15-tools](scripts.md#15-tools) from `https://mise.run` |
| Shells | `fish`, `zsh`, `zsh-syntax-highlighting`, `starship`, `atuin`, `zoxide`, `eza`, `micro`, `helix` | `fish` on Ubuntu comes from `ppa:fish-shell/release-4` (noble ships 3.7). macOS ships zsh. `starship` and `atuin` through mise on Ubuntu. `helix` (the `hx` alias calls `helix`, Arch's name) is Arch only |
| Editor and multiplexer | `neovim`, `tmux`, Victor Mono Nerd Font | Ubuntu: `neovim` through mise (`aqua:neovim/neovim`), `tmux` through mise (static `tmux/tmux-builds`: noble's 3.4 rejects `extended-keys-format` in `tmux.conf`). The font is `ttf-victor-mono-nerd` (Arch), the `font-victor-mono-nerd-font` cask (macOS), or a nerd-fonts release download into `~/.local/share/fonts/VictorMonoNerdFont` (Ubuntu, in [10-packages](scripts.md#10-packages)) |
| Neovim and tmux helpers | `ripgrep`, `fd`, `fzf`, `unzip`, `bat`, `lazygit`, `lazydocker`, `yazi`, `btop`, `television`, `serie`, `onefetch`, `gum` | Ubuntu: apt for `ripgrep`, `unzip` and `btop`, mise for the rest (apt's fzf predates `--fish`/`--tmux`; `fd` and `bat` install as `fdfind`/`batcat`). macOS ships unzip |
| yazi previewers and opener | `ffmpeg`, `7zip`, `poppler`, `resvg`, `imagemagick`, `mpv` | `7zip` is `sevenzip` on Homebrew; `poppler` is `poppler-utils` on apt. Ubuntu: `resvg` through mise (`aqua:linebender/resvg`, not in noble's archive); no `imagemagick` (yazi calls `magick`, ImageMagick 7, and noble ships 6) |
| tmux palette | `systemctl-tui`, `cloudflared`, `python` / `python3` | `systemctl-tui` (the palette item) is Linux only: pacman on Arch, mise `aqua:rgwood/systemctl-tui` on Ubuntu, nothing on macOS (no systemd). `cloudflared` runs ytunnel's tunnels: pacman, Homebrew, mise `aqua:cloudflare/cloudflared` on Ubuntu. `python` (Arch) / `python3` (apt) runs `atuin-pick`; macOS uses the Xcode CLT's `python3` |
| Git and forges | `github-cli`, `git-delta`, `diffnav`, `gitea-cli` | `github-cli` is `gh` on Homebrew and mise. `gitea-cli` is Gitea's CLI, `gt`: pacman and Homebrew only, with no apt package or mise spec, so on Ubuntu install it with upstream's script |
| chezmoi update | `topgrade` | The package upgrade [`chezmoi update`](scripts.md#90-topgrade) runs. AUR on Arch (pacman has no package), Homebrew on macOS, mise on Ubuntu |

Names some installed package already provides are skipped on Arch, and yay is bootstrapped when no helper exists ([10-packages](scripts.md#10-packages)).

### Shared

`packages.shared.gh_extensions`, installed by the gh-extensions script (lazygit's keys call them):

| Extension | Purpose |
| --- | --- |
| `davidraviv/gh-clean-branches` | `gh clean-branches`: delete local branches whose upstream is gone |
| `prdlk/gh-commit` | `gh commit` |
| `dlvhdr/gh-dash` | `gh dash`: PR and issue dashboard |

`packages.shared.cargo` lists `cargo-binstall` (installs the crates as prebuilt binaries), `cargo-update` (`cargo install-update -a`, topgrade's cargo step, which upgrades through binstall), `mandible` (the tmux-palette "mandible" item runs `~/.local/bin/mandible-pick`), `ytunnel` (the palette's ytunnel item), `tmux-expose` (tmux's `prefix E`) and `livediff` (lazygit's livediff custom command). [`run_onchange_after_15-tools.sh.tmpl`](scripts.md#15-tools) installs rustup when `cargo` is missing and cargo-binstall from its release script, then each crate `cargo install --list` lacks with `cargo binstall --no-confirm --locked --disable-telemetry` (a prebuilt binary where one exists, a source build otherwise). A `slim` install skips all of them.

`packages.shared.mise` lists the global mise tools on every OS: `ghq` (television's ghq-repos channel, nvim's project picker), `bun` (tmux-palette-plugin), `node` (Neovim's mermaid validator; `npx` for the skills sync, [25-skills](scripts.md#25-skills)), `uv` (`pj` / `pj-palette` Python project tasks), omp as `github:can1357/oh-my-pi` (not in the mise registry, so it uses the GitHub-releases backend, which installs the release binary as `omp`), `workmux`, and `github:hiroaqii/gitframe` (the palette's gitframe item; release binaries for Linux x86_64 and macOS arm64). The same script runs `mise use -g` for each one not yet in the global config (`~/.config/mise/config.toml`, local per machine), then `mise install` on the list. On Ubuntu the `mise` specs of `packages.tools` entries without an `apt` key are added to the list. A tool already there keeps its pinned version; `mise upgrade` updates them.

> [!NOTE]
> On Arch, AUR packages need `yay` or `paru`. The package script bootstraps `yay` when neither exists; only when that is impossible (running as root with no repo shipping yay) does it print a warning listing the skipped AUR packages and continue.

## aliases.yaml

The single source for aliases shared across shells. Each entry has a `section` and a list of `{ name, cmd }` items.

### Editors / file managers

| Alias | Command |
| --- | --- |
| `e` | `nvim` |
| `e.f` | `cd ~/.local/share/chezmoi/dot_config/fish && yazi` |
| `e.k` | `yazi ~/.config/kitty` |
| `e.v` | `yazi ~/.config/nvim/lua` |
| `e.y` | `yazi ~/.config/yazi` |
| `e.t` | `nvim ~/.config/tmux/tmux.conf` |
| `hx` | `helix` |

### Quick directory jumps

| Alias | Command |
| --- | --- |
| `cdc` | `cd ~/.config && yazi` |
| `cdl` | `cd ~/.local && yazi` |
| `cdw` | `cd ~/Downloads && yazi` |

### Tools

| Alias | Command |
| --- | --- |
| `dd` | `lazydocker` |
| `gg` | `lazygit` |
| `ff` | `exec fish` |
| `npx` | `bunx` |
| `sm` | `sudo micro` |
| `sd` | `ssh prad@<lan-host>` |
| `oc` | `opencode` |
| `lc` | `leetcode` |
| `tk` | `task` |

`dd` shadows coreutils `dd` in interactive shells.

## How aliases render

### bash and zsh

`dot_config/shell/aliases.sh.tmpl` renders to `~/.config/shell/aliases.sh`. Because it is a template it is written as a real file, not a symlink; edit the YAML and run `chezmoi apply` to regenerate it.

**dot_config/shell/aliases.sh.tmpl**

```sh
{{- range .aliases }}

# {{ .section }}
{{- range .items }}
alias {{ .name }}='{{ .cmd }}'
{{- end }}
{{- end }}
```

After the generated block the file adds shell-specific pieces that are not in the YAML:

| Name | Definition |
| --- | --- |
| `cpy` / `pst` | `wl-copy` / `wl-paste` when `wl-copy` exists |
| `q` | Function: if `$YAZI_ID` is set and `ya` exists, runs `ya emit quit` so the parent yazi also exits, then `exit` |
| `celar`, `claer` | Typo guards for `clear` |
| `ls` | `eza --icons`, when `eza` is installed |

`~/.bashrc` and `~/.zshrc` source it for interactive shells:

**dot_bashrc**

```sh
[ -f "$HOME/.config/shell/aliases.sh" ] && . "$HOME/.config/shell/aliases.sh"
```

See [bash and zsh](../shell/README.md) for the rest of those files.

### fish

`dot_config/fish/conf.d/20-aliases.fish.tmpl` renders the same YAML into `~/.config/fish/conf.d/20-aliases.fish`, so fish and bash/zsh define the same aliases. Each alias is written as the function fish's `alias` would define (`function name --wraps 'cmd' --description 'alias name cmd'; cmd $argv; end`), which skips `alias` itself at startup. Being a template it is written as a real file; edit the YAML, not the rendered file.

After the generated block come the fish-only aliases:

| Alias | Command |
| --- | --- |
| `vim` | `nvim` |
| `e.h` | `cd ~/.local/share/omarchy-desktop/dot_config/hypr && yazi` (the [desktop layer's](https://prad.codes/env/omarchy-desktop) Hyprland config) |
| `,,` | `cd ~/.local/share/chezmoi && yazi` |
| `..` | `cd ..` |

fish-only Bun aliases:

| Alias | Command |
| --- | --- |
| `br` | `bun run` |
| `br.d` | `bun run dev` |
| `br.b` | `bun run build` |
| `br.t` | `bun run test` |
| `bi` | `bun install` |
| `bg` | `bun install -g` (shadows fish's `bg` job-control builtin) |
| `bx` | `bunx` |

The file ends with the same extras as the sh version: `cpy`/`pst` clipboard detection, the `q` function, and, in interactive sessions only, `celar`/`claer` and `ls` → `eza --icons`. `clear` itself is an autoloaded function (`functions/clear.fish`), which is why it is not aliased. See [fish](../shell/fish.md).

> [!TIP]
> To add an alias for every shell, add it to `aliases.yaml` and run `chezmoi apply`.

## skills.yaml

Declares where agent skills come from. `skills.cli` is the pinned CLI (`skills@1.7.0`, run with `npx -y`), `skills.agents` the install targets (`[universal, claude-code]`), and `skills.source` the single source, `prdlk/skills`: every skill in it is installed and skills from any other source are removed. See the [Skills](../ai/skills.md) page.

## user.yaml

`name` and `email` are the git identity for `dot_gitconfig.tmpl`. `hosts` maps a short hostname (up to the first dot) to its accent colour (`"#rrggbb"`): goliath, prad-codes / srv748236, rsshub / srv933705, srv669808, srv751718, srv910053, each listed under its ssh alias and its own hostname. `.chezmoitemplates/host-accent` returns a host's accent: its `hosts` entry, else one of cyberdream's non-blue accents picked by `cksum` of the short name (the same rule as the script). It renders the pinned arms of [`host-accent`](../shell/scripts.md#host-accent) (`dot_local/bin/executable_host-accent.tmpl`) and this machine's colour in starship's user@host ([Starship](../shell/starship.md)), so the prompt over ssh matches that host's Ghostty ssh window and remote tmux tabs. Blue (`#5ea1ff`) stays the local accent.
