# dotfiles

My dev environment for Arch, macOS and Ubuntu, managed with [chezmoi](https://chezmoi.io).

## Install

```sh
gh auth login   # optional: private config repos need GitHub access
sh -c "$(curl -fsSL https://raw.githubusercontent.com/prdlk/dotfiles/main/install.sh)"
```

`install.sh` installs chezmoi into `~/.local/bin`, then runs `chezmoi init --apply`. Init asks all questions first: the **master password** (it decrypts the secrets; press Enter to skip them), **Install** (`full`, or `slim` for servers), whether to replace a config in the way (the old copy stays), and the sudo password. Then it makes fish your login shell. The apply then runs without a stop. Arguments go to `chezmoi init`, for example `-- --promptChoice 'Install=slim'`.

## Update

```sh
update   # every chezmoi layer on the machine, then topgrade, then reload tmux and Ghostty
```

More in the [docs](docs/README.md): [set up a machine](docs/tutorials/set-up-a-machine.md), [how-to guides](docs/README.md#how-to-guides-do-a-task), [reference](docs/README.md#reference-look-up-facts).
