# About packages and platforms

## One manifest, no picker

`.chezmoidata/packages.yaml` lists every tool that the configs use. This includes tools that only an alias, a key binding, a palette item or an opener calls. Examples: `eza` for `ls`, `mpv` for yazi. If a config calls a binary, the manifest must install it. Then a new machine works after one apply, with no "command not found" later.

`chezmoi apply` installs everything in the manifest. There is no per-package picker and there are no machine roles. Earlier versions used machine roles to gate the desktop config. The desktop config moved to its own [layer](layers.md), so no roles are necessary. The one choice is the Install choice: `slim` skips the cargo crates, for servers.

## The OS decides

What changes per machine comes from the OS: `.chezmoi.os` and `.chezmoi.osRelease`, reduced by the `os-family` template to `arch`, `debian` or `darwin`. Each `packages.tools` entry says how each family gets the tool. A missing key means that the OS does not get it.

Every config in this repo must work on Arch, macOS and Ubuntu, or be gated on `.chezmoi.os` in `.chezmoiignore.tmpl` or in the script. Desktop configs go to the desktop layer instead (see [Layers](layers.md)).

## Why mise on Ubuntu

Ubuntu 24.04 (noble) ships old versions of many tools, and it renames some binaries (`batcat`, `fdfind`). Examples: fzf 0.44 has no `--accept-nth`, which `pick` needs. tmux 3.4 rejects `extended-keys-format`. So the `mise` key is the Ubuntu fallback. An entry without `apt` gets the tool from mise, often as a static binary from GitHub releases (`aqua:` specs). fish 4 comes from its PPA for the same reason.

## Why mise for shared CLIs

CLIs that mise can install go into `packages.shared.mise`, not into a curl installer. mise pins versions, upgrades them with `mise upgrade`, and works the same on every OS. [15-tools](../reference/chezmoi-scripts.md#15-tools) uses curl only for rustup and, on Ubuntu, for mise itself.

## Why only missing packages

[10-packages](../reference/chezmoi-scripts.md#10-packages) skips a name that is already a command on `PATH`. A tool installed another way (a source build, a vendor installer) has files that the package would collide with. A failed transaction falls back to one package at a time, and the apply continues with a warning. An apply never upgrades a package; see [Updates](updates.md#no-upgrades-on-apply).
