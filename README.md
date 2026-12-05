# dotfiles

My dev environment for Arch, macOS and Ubuntu, managed with [chezmoi](https://chezmoi.io).

## Install

```sh
gh auth login   # private config repos need GitHub access
sh -c "$(curl -fsLS get.chezmoi.io)" -- -b ~/.local/bin init --apply prdlk/dotfiles
```

It asks two things: the **master password**, which decrypts secrets (press enter to skip them), and **Install**: `full`, or `slim` for servers (no cargo crates).

## Update

```sh
chezmoi update
```

More in [docs](docs/README.md).
