# How to fix common problems

## gh extensions are missing

[20-gh-extensions](../reference/chezmoi-scripts.md#20-gh-extensions) skips when gh is not logged in, and it exits 0. So a plain `chezmoi apply` does not run it again.

1. Run `gh auth login`.
2. Install each extension of `packages.shared.gh_extensions`: `gh extension install <owner>/<repo>`.

Or clear the onchange state and apply. This runs every `run_onchange_` script again:

```sh
chezmoi state delete-bucket --bucket=entryState
chezmoi apply
```

## The apply stops and asks you to run chezmoi init

A config is in the way of an external, and init has no answer for it.

1. Run `chezmoi init`.
2. Answer the question: replace (keep a `.bak-<time>` copy) or keep.
3. Run `chezmoi apply`.

## A clone of a private repo fails

`could not read Username for https://github.com` means that git has no GitHub credentials.

1. Run `gh auth login`. It sets up the git credential helper.
2. Run `chezmoi init`, then `chezmoi apply`.

## Secrets are missing

On a new machine with the password store, the secrets come with the second apply: run `chezmoi apply` again. If they are still missing, check each condition of [`pass-ready`](../reference/ssh-and-gpg.md#pass-ready):

1. `chezmoi data | grep secrets` shows `true`. Otherwise see [Use the password store on a machine](manage-secrets.md#use-the-password-store-on-a-machine).
2. `~/.password-store/.gpg-id` exists. Otherwise git has no HTTPS credentials for prad.codes: log in (for example with `gt`), then run `chezmoi apply`.
3. `gpg --list-secret-keys` shows the key. Otherwise the machine has no usable age key (the apply prints a warning when the key does not match the recipient): run `chezmoi init`, type the master password, and run `chezmoi apply` twice. With the key on the YubiKey, plug in the card and run `gpg --card-status`.

## An external does not update

`chezmoi update` prints `warning: <target>: git pull … failed; left as it was`. The checkout has local commits or conflicting changes.

1. Go to the checkout.
2. Commit and push, or stash, the local changes.
3. Run `chezmoi apply --refresh-externals <target>`.

## fish is not the login shell

Init step 6 needs a terminal. Run `chezmoi init` in a terminal. If the step fails, it prints a `✗` line with the reason. New tmux panes use the new shell only after a new tmux server: run `tmux kill-server`.

## .bak files appear next to configs

A tool replaced a symlink with a changed file. [06-overrides](../reference/chezmoi-scripts.md#06-overrides) moved the file to `<file>.bak-<time>` and made the link again.

1. Compare the `.bak` file with the repo file.
2. Copy the changes that you want into the repo file.
3. Delete the `.bak` file.

## atuin fails with a migration error

`migration … was previously applied but is missing in the resolved migrations` means that an old atuin binary runs. Keep only `~/.atuin/bin/atuin`: remove any package-manager copy (`pacman -Rns atuin`, `brew uninstall atuin`, `mise unuse -g atuin`; `chezmoi apply` does this when 15-tools runs), then run `atuin update`.

## The fish colors are not cyberdream

The repo ships the theme but does not select it. Run once per machine:

```sh
fish_config theme save cyberdream
```

## A new tmux plugin is missing

Run `chezmoi apply`. [45-tmux-plugins](../reference/chezmoi-scripts.md#45-tmux-plugins) clones it. Or press `prefix I`.
