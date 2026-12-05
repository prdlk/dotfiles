# dotfiles

My dev environment for Arch, macOS and Ubuntu, managed with [chezmoi](https://chezmoi.io).

## Install

```sh
gh auth login   # private config repos need GitHub access
sh -c "$(curl -fsLS get.chezmoi.io)" -- -b ~/.local/bin init --apply prdlk/dotfiles
```

It asks one thing: the **master password**, which decrypts secrets. Press enter to skip them.

## Update

```sh
chezmoi update
```

More in [docs](docs/README.md).
