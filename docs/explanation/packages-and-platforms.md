# About packages and platforms

## One manifest, no picker

`.chezmoidata/packages.yaml` lists every tool that the configs use. This includes tools that only an alias, a key binding, a palette item or an opener calls. Examples: `eza` for `ls`, `mpv` for yazi. If a config calls a binary, the manifest must install it. Then a new machine works after one apply, with no "command not found" later.

`chezmoi apply` installs everything in the manifest. There is no per-package picker and there are no machine roles. Earlier versions used machine roles to gate the desktop config. The desktop config moved to its own [layer](layers.md), so no roles are necessary. The one choice is the Install choice: `slim` skips the cargo crates (and rustup), for servers.

## The OS decides

What changes per machine comes from the OS: `.chezmoi.os` and `.chezmoi.osRelease`, reduced by the `os-family` template to `arch`, `debian` or `darwin`. Each `packages.tools` entry says how each family gets the package. A missing key means that the OS does not get it. A `packages.mise` entry gets an `os` list only when the tool has no build for every OS.

Every config in this repo must work on Arch, macOS and Ubuntu, or be gated on `.chezmoi.os` in `.chezmoiignore.tmpl` or in the script. Desktop configs go to the desktop layer instead (see [Layers](layers.md)).

## Why mise for every CLI tool

mise installs every CLI tool it can, on every OS (`packages.mise`). One entry then works the same on Arch, macOS and Ubuntu, and gets the same version. The OS package managers lag behind and differ: Ubuntu 24.04 (noble) ships fzf 0.44, which has no `--accept-nth` that `pick` needs, and tmux 3.4, which rejects `extended-keys-format`; it also renames binaries (`batcat`, `fdfind`). mise often installs a static binary from GitHub releases (`aqua:` and `github:` specs).

The OS package manager keeps what mise does not install: system libraries, build tools, the fish login shell, fonts and macOS apps. fish 4 comes from its PPA on Ubuntu for the same reason as above.

The tools go into `~/.config/mise/conf.d/dotfiles.toml` at `"latest"`, so `mise upgrade` moves each to its newest release. `~/.config/mise/config.toml` stays local: a pin made there with `mise use -g` wins.

When a tool moves to mise, `replaces` names the Homebrew or AUR package that an earlier manifest installed. [15-tools](../reference/chezmoi-scripts.md#15-tools) removes it once mise has the tool, so two copies are not upgraded side by side. On Arch, Omarchy's own pacman copies stay.

Cargo crates are mise `cargo:` tools too. rustup supplies the cargo they build with, not mise's `rust`: a global mise `rust` sets `RUSTUP_TOOLCHAIN` and overrides every project's `rust-toolchain.toml`. [15-tools](../reference/chezmoi-scripts.md#15-tools) uses curl only for rustup, atuin and, where it is missing, mise itself.

## Why only missing packages

[10-packages](../reference/chezmoi-scripts.md#10-packages) skips a name that is already a command on `PATH`. A tool installed another way (a source build, a vendor installer) has files that the package would collide with. A failed transaction falls back to one package at a time, and the apply continues with a warning. An apply never upgrades a package; see [Updates](updates.md#no-upgrades-on-apply).
