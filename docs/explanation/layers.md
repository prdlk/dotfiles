# About the layers

A machine can have up to three chezmoi sources. Each source is a layer with its own checkout, config and state.

| Layer | Source | Command | Contents |
| --- | --- | --- | --- |
| Dotfiles (this repo) | `~/.local/share/chezmoi` | `chezmoi` | Shells, editors, tmux, TUI tools, the Ghostty config. Arch, macOS, Ubuntu. |
| Umbriel | `~/.local/share/umbriel-desktop` | `chezmoi-umbriel` | The Umbriel desktop pieces |
| Omarchy desktop | `~/.local/share/omarchy-desktop` ([env/omarchy-desktop](https://prad.codes/env/omarchy-desktop)) | `chezmoi-desktop` | Hyprland, Waybar, uwsm, vicinae, fontconfig, mimeapps, systemd user units, `omarchy-*` scripts, `~/.config/omarchy`, kitty, desktop packages (the Ghostty package on Arch), free-router |

## Why the dotfiles layer is shell-only

The dotfiles work on servers, on macOS and on Ubuntu. None of these has a Wayland desktop. If the dotfiles contained the desktop config, every machine would need conditions for it, and a desktop error could stop `chezmoi apply` on a server.

So the dotfiles never clone, apply or call another layer. A failure in the desktop layer cannot break `chezmoi apply`. Anything that makes sense only on Omarchy or Hyprland goes into the desktop layer.

The only Omarchy condition in this repo is small: on Omarchy, the desktop layer owns `~/.config/tmux-palette/theme.json`, so this repo ignores that file there.

## How the layers meet

Each wrapper `~/.local/bin/chezmoi-<name>` runs `exec chezmoi` with the source, config and state of its layer. The [`update`](../reference/scripts.md#update) script finds every wrapper. It updates the dotfiles first, then each wrapper (Umbriel before the Omarchy desktop, because a desktop apply uses the Umbriel checkout as it is). Then it starts topgrade once.

The layers also share some resources:

- The age key. The desktop layer encrypts free-router's env to the same recipient, so one master password unlocks both.
- The theme. On Omarchy, the desktop layer renders theme files that tmux, lazygit and the tmux palette of this repo load.
- The terminals. Ghostty's config is here, because it is the tmux host on macOS too; the desktop layer installs its Arch package and launches it (`SUPER + SHIFT + G` runs `ghostty-ssh`). kitty is in the desktop layer.

## Install order

Install the dotfiles first. Then, on Omarchy only, install the desktop layer with its own `install.sh`. That script also installs chezmoi if it is missing. See [Install variants](../how-to/install-variants.md#add-the-omarchy-desktop-layer).
