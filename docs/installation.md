# Installation

Install chezmoi and apply these dotfiles with one command on Arch, macOS or Ubuntu.

## init, apply, update

| Command | Does | Never |
| --- | --- | --- |
| `chezmoi init` | Sets up a new machine: clones this repo and asks every question up front ([Prompts](#first-apply)), writing `~/.config/chezmoi/chezmoi.toml`. `chezmoi init --apply` also applies | — |
| `chezmoi apply` | Installs the tools (`10-packages`, `15-tools`, `20-gh-extensions`, `25-skills`, `35-yazi-plugins`, …), places the configs as symlinks, clones missing externals | Pulls externals, upgrades packages |
| `chezmoi update` | Pulls this repo, applies, syncs every external (`05-externals`: `git pull --ff-only` in each checkout), then starts topgrade last in a tmux window of its own (`90-topgrade`) and returns | — |
| `update` | Every chezmoi layer on the machine (`chezmoi`, then `chezmoi-umbriel`, `chezmoi-desktop`, …), then topgrade once, then reloads tmux and Ghostty ([`update`](shell/scripts.md#update)) | — |

See [Updating](#updating) and [Scripts](chezmoi/scripts.md).

## Before you run it

1. **Prerequisites per OS**

   | OS | Needs |
   | --- | --- |
   | Arch / [Omarchy](https://omarchy.org) | `sudo` for pacman. Omarchy provides `yay` and a working AUR setup; on plain Arch the package script bootstraps `yay`. |
   | macOS | `curl`. The package script installs Homebrew, which brings the Xcode command line tools. |
   | Ubuntu (24.04) | `sudo`, `curl`, `git`. |

   On Omarchy the desktop layer (Hyprland config, Waybar, uwsm, the `omarchy-*` scripts) is a separate chezmoi source, [env/omarchy-desktop](https://prad.codes/env/omarchy-desktop), installed on its own after these dotfiles. It layers on top of the Omarchy install and does not replace it. See [Omarchy desktop layer](#omarchy-desktop-layer).

2. **Master password**

   Secrets (SSH keys, `secrets.fish`) are age-encrypted in the repo. Their key, `key.txt.age`, is committed encrypted with the master password, and `chezmoi init` asks for that password first (three tries), writing the key to `~/.config/chezmoi/key.txt`. Press enter instead to skip the secrets: they are then left out of the apply. Nothing needs copying between machines; the desktop layer encrypts free-router's env to the same key. See [Master password](chezmoi/config.md#master-password).

3. **GitHub credentials (all OSes)**

   Several GitHub repos this setup pulls are private: the prdlk/omp external (cloned on the first apply). On Omarchy the desktop layer adds prdlk/hypr (submodule), prdlk/omarchy and prdlk/kitty. prdlk/nvim is public. An unauthenticated clone fails with `could not read Username for https://github.com`. Before the one-liner, install `gh` and run `gh auth login` (it sets up git's HTTPS credential helper), or configure another credential helper or a token.

4. **Repository access**

   [prdlk/dotfiles](https://github.com/prdlk/dotfiles) is public, so its HTTPS clone needs no credentials. Use the SSH remote (`git@github.com:prdlk/dotfiles.git`) if you plan to push.

## One-liner

```sh
sh -c "$(curl -fsLS get.chezmoi.io)" -- init --apply https://github.com/prdlk/dotfiles.git
```

This is chezmoi's official install script. It installs chezmoi to `./bin` (run it from `~` or pass `-b ~/.local/bin`), clones the repo into `~/.local/share/chezmoi`, and runs `chezmoi apply`.

## Options

Arguments after `--` go to chezmoi:

**SSH**

```sh
sh -c "$(curl -fsLS get.chezmoi.io)" -- -b ~/.local/bin init --apply git@github.com:prdlk/dotfiles.git
```

**Dry run**

```sh
sh -c "$(curl -fsLS get.chezmoi.io)" -- -b ~/.local/bin init https://github.com/prdlk/dotfiles.git
chezmoi diff
chezmoi apply
```

**chezmoi only**

```sh
sh -c "$(curl -fsLS get.chezmoi.io)" -- -b ~/.local/bin --version
```

| Flag | Effect |
| --- | --- |
| `-b <dir>` | Install directory (default `./bin`) |
| `-t <tag>` | chezmoi release tag (default `latest`) |
| `-d` | Debug logging |

## What differs per OS

There are no machine roles. The OS decides, through the [`os-family` template](chezmoi/config.md#os-family): `arch` for Arch and anything with `ID_LIKE=arch` (Omarchy), `debian` for Ubuntu and Debian, `darwin` for macOS.

| | Arch / Omarchy | macOS | Ubuntu |
| --- | --- | --- | --- |
| System packages | pacman, plus AUR through `yay`/`paru` | Homebrew formulae and casks | apt |
| Package source in `packages.tools` | `arch`, `aur` | `brew`, `cask` | `apt`, else `mise` |
| Package manager bootstrap | `yay` if no AUR helper | Homebrew | mise (`mise.run`) and the fish PPA |
| Victor Mono Nerd Font | `ttf-victor-mono-nerd` package | `font-victor-mono-nerd-font` cask | Downloaded into `~/.local/share/fonts/VictorMonoNerdFont` |
| Font cache | pacman's fontconfig hook | n/a | `fc-cache` after the download |
| Omarchy desktop layer | Applied when `omarchy` is on `PATH` | Not applied | Not applied |

Known gaps: the `cpy`/`pst` aliases use `wl-copy`/`wl-paste` (Wayland); lazygit's link opener is Omarchy-specific; `helix` is installed on Arch only. The terminals (Ghostty, kitty) come with the [desktop layer](#omarchy-desktop-layer), not these dotfiles.

## First apply

1. **Prompts**

   `.chezmoi.toml.tmpl` asks for the **master password** (while `~/.config/chezmoi/key.txt` is missing or is not the key for the configured recipient; three tries; enter skips the secrets), then **Install**: `full` (everything in `.chezmoidata/packages.yaml`) or `slim` (no cargo crates; the servers), then whether to **replace** each existing config in the way of an external (default yes; the old copy is kept as `<dir>.bak-<time>`), and on a first init the **sudo** password. Everything is asked here; the apply asks nothing. Without a terminal pass `--promptChoice 'Install=slim'`. See [Configuration](chezmoi/config.md#prompts).

2. **Packages**

   `run_onchange_before_10-packages` installs the `packages.tools` entries of `.chezmoidata/packages.yaml` with the OS package manager (pacman and yay, Homebrew, or apt) before any file is written. See [Scripts](chezmoi/scripts.md).

3. **Files and externals**

   Configs are linked into `$HOME` (symlink mode), television's included. The neovim config, the tmux plugins tpm, treemux and tmux-palette-plugin, and the omp config are cloned as externals; apply clones a missing one and never pulls. Where something already sits at one of those paths, `run_before_05-externals` acts on the init answer: replace moves it to `<dir>.bak-<time>` and clones, keep skips that external. A local file sitting where a managed link belongs is moved to `<file>.bak-<time>` and re-linked, and links to files removed from the repo are cleaned up. See [Externals and ignore rules](chezmoi/externals-and-ignore.md).

4. **Post-apply scripts**

   rustup, cargo-binstall and the cargo crates, mise itself on Ubuntu, the global mise tools (`ghq`, `bun`, `node`, `uv`, omp, `workmux`), then gh extensions (from a fish session), skills, the bat cache, the yazi plugins and the tmux plugins; then links left behind by files deleted from the repo are removed. tpm arrives earlier as an external. `90-topgrade` runs last but does nothing outside `chezmoi update`. The desktop layer is applied by its own `chezmoi-desktop` (or `update`), never by this apply.

> [!NOTE]
> The gh extension script skips with a warning until `gh auth login` has run. A skipped run still exits 0, so a plain `chezmoi apply` does not retry it. See [Scripts](chezmoi/scripts.md#20-gh-extensions) for how to re-run it.

## Omarchy desktop layer

The Omarchy overrides live in [env/omarchy-desktop](https://prad.codes/env/omarchy-desktop), a separate chezmoi source at `~/.local/share/omarchy-desktop`. These dotfiles stay shell-only and never apply it; install it once, after them:

```sh
sh -c "$(curl -fsSL https://prad.codes/env/omarchy-desktop/raw/branch/main/install.sh)"
```

That clones the layer and applies it. The layer installs `~/.local/bin/chezmoi-desktop`, chezmoi with the layer's own source, config and state; use it like chezmoi afterwards: `chezmoi-desktop diff`, `chezmoi-desktop apply`, `chezmoi-desktop update`. See the [desktop layer's README](https://prad.codes/env/omarchy-desktop/src/branch/main/README.md) and [docs](https://prad.codes/env/omarchy-desktop/src/branch/main/docs/README.md).

## Updating

```sh
update           # every layer on the machine, then topgrade, then reload tmux and Ghostty
chezmoi update   # these dotfiles only: pull, apply, sync every external, topgrade
chezmoi diff     # what apply would change
```

`chezmoi update` runs, in order: `git pull` in `~/.local/share/chezmoi`; the apply, with [05-externals](chezmoi/scripts.md#05-externals) first running `git pull --ff-only --no-rebase` in every external checkout (one that cannot fast-forward is left as it is, with a warning; one that moved prints `<target>: <old>..<new>`); then [90-topgrade](chezmoi/scripts.md#90-topgrade), which starts [topgrade](tools/topgrade.md) in a tmux window named `topgrade` ([`topgrade-window`](shell/scripts.md#topgrade-window): `omarchy update` on Omarchy, pacman on Arch, apt on Ubuntu, Homebrew on macOS, then the tool updaters; config `dot_config/topgrade.toml.tmpl`) and returns at once. Switch to that window for the sudo password; it reports every step OK or the failed steps and stays open until Enter. `chezmoi apply` never pulls externals or upgrades packages; `chezmoi apply --refresh-externals` pulls the externals through chezmoi without the rest.

[`update`](shell/scripts.md#update) is the one command for everything: it updates these dotfiles, then every other layer with a `~/.local/bin/chezmoi-*` wrapper (Umbriel before the Omarchy desktop layer), each with `update --init --refresh-externals`; then starts topgrade once (the dotfiles' `90-topgrade` defers to it); then reloads tmux (`tmux source-file`) and Ghostty (SIGUSR2). `update --apply` applies every layer without pulling or upgrading.

