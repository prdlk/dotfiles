# Set up a new machine

In this tutorial, we set up a new machine from nothing to a working shell environment: fish, tmux, Neovim and the pickers. We use the bootstrap script, answer the init questions, and then try the result. It takes 10 to 30 minutes, most of it for package downloads.

We use Arch, macOS or Ubuntu 24.04. You need a user account with `sudo` (on Linux) and a terminal.

## 1. Get the prerequisites

Make sure that `curl` is installed. On Ubuntu, install it:

```sh
sudo apt-get install -y curl
```

On macOS and Arch, `curl` is already there. You do not need git; chezmoi has it built in.

Some repos that we clone are private. Log in to GitHub now, if you have the `gh` CLI:

```sh
gh auth login
```

If you do not have `gh` yet, continue. The private repos are then skipped, and you can add them later.

## 2. Run the bootstrap script

Run this command:

```sh
sh -c "$(curl -fsSL https://dots.prd.lk/install.sh)"
```

The script installs chezmoi into `~/.local/bin`. Then it runs `chezmoi init --apply`. You see the line:

```text
install.sh: running: chezmoi init --apply  https://github.com/prdlk/dotfiles.git
```

## 3. Answer the questions

`chezmoi init` asks all its questions now, before any change. After the questions, the apply runs without a stop.

1. **Master password.** Type it to unlock the GPG key, which decrypts the password store. A correct password shows `✓ Password accepted; secrets unlocked.` If you do not have the password, press Enter. The machine then works without secrets.
2. **Install.** Type `full` for a workstation. (`slim` is for servers.)
3. **Password store.** Type `yes` on your own machine to get the secrets (the ssh key, API keys). Accept the default (no) on a server or a shared machine.
4. **Replace.** If a config is already in the way (for example an old `~/.config/nvim`), init asks to replace it. Accept the default. The old copy stays as `<path>.bak-<time>`.
5. **sudo password.** Type it once. The package install then does not stop to ask.
6. **fish.** Init installs fish and makes it your login shell. You see progress lines, then `✓ Login shell is now …/fish; new logins and tmux sessions use it.`

Notice that steps 1, 4 and 5 do not always appear. Init asks only what is still open.

## 4. Watch the apply

The apply installs the system packages first. On Ubuntu and macOS this is the longest part. Then it links the configs, clones the externals (Neovim, the tmux plugins), and installs the other tools.

When the command ends, you get your prompt back. Check the result:

```sh
chezmoi diff
```

The output is empty. That means that the machine matches the repo.

If you answered yes at **Password store**, run `chezmoi apply` once more. The first apply cloned the store and wrote the GPG key; the second writes the secrets.

## 5. Try the new environment

1. Close the terminal and open a new one. Notice the new prompt: `❯`, with the time on the right. This is fish with Starship.
2. Run `tmux`. Notice the tabs at the top, with an icon per program.
3. Press `ctrl+space`. The command palette opens. Type `yazi` and press Enter. A file manager opens in a new window. Press `q` to close it.
4. Press `ctrl+o` at the prompt. A list of your repos opens. Press Esc to close it.
5. Type `e` and press Enter. Neovim starts with the prdlk/nvim config. Type `:q` to quit.

## 6. Update later

To get new changes from the repo and upgrade the packages, run:

```sh
update
```

topgrade runs in a tmux window named `topgrade`. Switch to it, type the sudo password, and wait for `topgrade: every step OK`.

## What we did

We installed chezmoi, answered the init questions, and applied the dotfiles. The machine now has fish as its login shell, tmux with its palette, Neovim, and the pickers.

Next steps:

- [Make a first change](make-a-first-change.md) to learn the edit cycle.
- On Omarchy, [add the desktop layer](../how-to/install-variants.md#add-the-omarchy-desktop-layer).
- Read [About init, apply and update](../explanation/updates.md) to understand the commands.
