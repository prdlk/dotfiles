# How to install in other ways

The [tutorial](../tutorials/set-up-a-machine.md) shows the default install. This guide shows the variants. All options are in [install.sh and chezmoi init](../reference/init.md).

## Install without a terminal

Without a terminal (a script, a container without `-it`), init cannot ask questions. Give the Install choice as an argument:

```sh
sh -c "$(curl -fsSL https://dots.prd.lk/install.sh)" -- --promptChoice 'Install=slim'
```

The master password, sudo and fish steps do nothing without a terminal. To get them later, run `chezmoi init` in a terminal. Like Install, the Password store question needs its answer as an argument: add `--promptBool 'Password store=true'` (or `=false`).

## Install a server

1. Use `--promptChoice 'Install=slim'`, or select `slim` at the prompt. This skips rustup and the cargo crates.
2. Answer no at **Password store** (the default), or use `--promptBool 'Password store=false'`. The server then gets no ssh key and no API keys. Press Enter at the master password prompt if the server must not have the GPG key either.

Without GitHub credentials, the private externals are skipped automatically.

## Clone over SSH

If you plan to push from the new machine, clone the SSH remote:

```sh
DOTFILES_REPO=git@github.com:prdlk/dotfiles.git sh -c "$(curl -fsSL https://dots.prd.lk/install.sh)"
```

The SSH clone needs a key that GitHub accepts. Use `DOTFILES_REPO` also for a fork.

## Look before you apply

1. Install chezmoi only:

   ```sh
   sh -c "$(curl -fsLS get.chezmoi.io)" -- -b ~/.local/bin
   ```

2. Clone and answer the questions, without an apply:

   ```sh
   ~/.local/bin/chezmoi init https://github.com/prdlk/dotfiles.git
   ```

3. Show the changes: `chezmoi diff`.
4. Apply: `chezmoi apply`.

## Apply an existing checkout

If `~/.local/share/chezmoi` already holds the repo, `install.sh` runs `chezmoi apply` only. It does not pull, and it ignores arguments. To pull first, run `chezmoi update`.

## Test on Ubuntu in a container

1. Start a container with the repo mounted:

   ```sh
   docker run --rm -it -v ~/.local/share/chezmoi:/root/.local/share/chezmoi ubuntu:24.04
   ```

2. Install `curl` in the container: `apt-get update && apt-get install -y curl`.
3. Run `sh ~/.local/share/chezmoi/install.sh`. The script finds the checkout and applies it.

## Add the Omarchy desktop layer

Do this only on Omarchy, after the dotfiles.

1. Run the installer of the layer:

   ```sh
   sh -c "$(curl -fsSL https://prad.codes/env/omarchy-desktop/raw/branch/main/install.sh)"
   ```

   It installs chezmoi if it is missing, clones the layer to `~/.local/share/omarchy-desktop`, and applies it.

2. Use `chezmoi-desktop` for that layer, as you use `chezmoi`: `chezmoi-desktop diff`, `chezmoi-desktop apply`.

`update` includes the layer automatically. See [Layers](../explanation/layers.md) and the [desktop layer docs](https://prad.codes/env/omarchy-desktop/src/branch/main/docs/README.md).
