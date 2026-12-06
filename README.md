# dotfiles

My dev environment for Arch, macOS and Ubuntu, managed with [chezmoi](https://chezmoi.io).

## Install

```sh
gh auth login   # private config repos need GitHub access
sh -c "$(curl -fsLS get.chezmoi.io)" -- -b ~/.local/bin init --apply prdlk/dotfiles
```

It asks everything up front, then applies without stopping: the **master password**, which decrypts secrets (press enter to skip them), **Install**: `full`, or `slim` for servers (no cargo crates), whether to replace any existing config in the way of a cloned one (the old copy is kept), and the sudo password.

## Update

```sh
update   # every chezmoi layer on the machine, then topgrade, then reload tmux and Ghostty
```

More in [docs](docs/README.md).
