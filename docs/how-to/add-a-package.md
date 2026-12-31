# How to add a package

Add a package when a config starts to call a new binary. Do it in the same change as the config. Desktop-only packages (Wayland tools, GUI apps) go to the desktop layer.

## Add a CLI tool

Use mise when it can install the tool. Check with `mise registry <tool>`, or use a backend spec such as `github:owner/repo` or `aqua:owner/repo`. Do not add a curl installer.

1. Add one entry to `packages.mise` in `.chezmoidata/packages.yaml`, in the correct group:

   ```yaml
   - {tool: fd}
   ```

   Add `os` when the tool has no build for every OS, and a `packages.tools` entry for the other OSes. Add `replaces` when an earlier manifest installed it with Homebrew or the AUR.

2. Run `chezmoi apply`. [15-tools](../reference/chezmoi-scripts.md#15-tools) runs `mise install` for it.

The keys are in [packages.mise](../reference/data.md#packagesmise).

## Add a cargo crate

1. Add `{tool: "cargo:<crate>", full: true}` to `packages.mise`.
2. Run `chezmoi apply`. mise builds it with rustup's cargo. `slim` machines skip it.

## Add a system package

For what mise does not install: libraries, build tools, fonts, macOS casks.

1. Find the package name on each OS:

   | OS | Check |
   | --- | --- |
   | Arch | `pacman -Si <pkg>`, or the AUR: `https://aur.archlinux.org/rpc/v5/info?arg[]=<pkg>` |
   | macOS | `https://formulae.brew.sh/api/formula/<name>.json` (or `cask/<name>.json`) |
   | Ubuntu | `https://packages.ubuntu.com/noble/<pkg>` |

2. Add one entry to `packages.tools` in `.chezmoidata/packages.yaml`, in the correct group:

   ```yaml
   - {arch: ffmpeg, brew: ffmpeg, apt: ffmpeg}
   ```

   Use `aur` instead of `arch` for an AUR package, and `cask` for a macOS app. Leave out a key to skip that OS.

3. Run `chezmoi apply`. The changed list runs [10-packages](../reference/chezmoi-scripts.md#10-packages) again.

The key meanings are in [packages.tools](../reference/data.md#packagestools).

## Add a gh extension

1. Add `<owner>/<repo>` to `packages.shared.gh_extensions`.
2. Run `chezmoi apply`. If gh is not logged in, see [Troubleshoot](troubleshoot.md#gh-extensions-are-missing).

## Remove a package

1. Remove the entry from `packages.yaml`.
2. Remove the package by hand on each machine. chezmoi does not uninstall packages.
