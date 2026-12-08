# dotfiles

My dev environment for Arch, macOS and Ubuntu, managed with [chezmoi](https://chezmoi.io).

## Install

```sh
gh auth login   # optional: private config repos need GitHub access
sh -c "$(curl -fsSL https://dots.prd.lk/install.sh)"
```

`install.sh` installs chezmoi into `~/.local/bin`, then runs `chezmoi init --apply`. Init asks all questions first: the **master password** (it decrypts the GPG key; press Enter to skip it), **Install** (`full`, or `slim` for servers), **Password store** (whether this machine clones the private password store and renders its secrets with `pass`; default no), whether to replace a config in the way (the old copy stays), and the sudo password. Then it makes fish your login shell. The apply then runs without a stop. Arguments go to `chezmoi init`, for example `-- --promptChoice 'Install=slim'`.

## Update

```sh
update   # every chezmoi layer on the machine, then topgrade, then reload tmux and Ghostty
```

More in the [docs](docs/README.md): [set up a machine](docs/tutorials/set-up-a-machine.md), [how-to guides](docs/README.md#how-to-guides-do-a-task), [reference](docs/README.md#reference-look-up-facts).
