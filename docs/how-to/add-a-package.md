# How to add a package

Add a package when a config starts to call a new binary. Do it in the same change as the config. Desktop-only packages (Wayland tools, GUI apps) go to the desktop layer.

## Add a system package

1. Find the package name on each OS:

   | OS | Check |
   | --- | --- |
   | Arch | `pacman -Si <pkg>`, or the AUR: `https://aur.archlinux.org/rpc/v5/info?arg[]=<pkg>` |
   | macOS | `https://formulae.brew.sh/api/formula/<name>.json` (or `cask/<name>.json`) |
   | Ubuntu | `https://packages.ubuntu.com/noble/<pkg>` |
   | mise | `mise registry <tool>` |

2. Add one entry to `packages.tools` in `.chezmoidata/packages.yaml`, in the correct group:

   ```yaml
   - {arch: fd, brew: fd, mise: fd}
   ```

   Use `aur` instead of `arch` for an AUR package, and `cask` for a macOS app. Leave out a key to skip that OS.

3. On Ubuntu, use `mise` instead of `apt` when apt's version is years old or the binary has another name (`batcat`, `fdfind`).
4. Run `chezmoi apply`. The changed list runs [10-packages](../reference/chezmoi-scripts.md#10-packages) again.

The key meanings are in [packages.tools](../reference/data.md#packagestools).

## Add a CLI from mise

If mise can install the tool, add it to `packages.shared.mise`. Do not add a curl installer.

1. Add the tool name or backend spec to `packages.shared.mise` (for example `github:owner/repo`).
2. Run `chezmoi apply`. [15-tools](../reference/chezmoi-scripts.md#15-tools) runs `mise use -g` for it.

## Add a cargo crate

1. Add the crate to `packages.shared.cargo`.
2. Run `chezmoi apply`. `slim` machines skip it.

## Add a gh extension

1. Add `<owner>/<repo>` to `packages.shared.gh_extensions`.
2. Run `chezmoi apply`. If gh is not logged in, see [Troubleshoot](troubleshoot.md#gh-extensions-are-missing).

## Remove a package

1. Remove the entry from `packages.yaml`.
2. Remove the package by hand on each machine. chezmoi does not uninstall packages.
