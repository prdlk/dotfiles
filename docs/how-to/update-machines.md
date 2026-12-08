# How to update a machine

## Update everything

Run:

```sh
update
```

`update` updates every chezmoi layer (pull, apply, pull externals), starts topgrade in a tmux window named `topgrade`, then reloads tmux and Ghostty. It returns before topgrade ends.

1. Answer the `gum confirm` "Upgrade packages with topgrade now?" (Enter = Yes; No skips this run).
2. Switch to the `topgrade` window.
3. Type the sudo password.
4. Read the result line: `topgrade: every step OK`, or `topgrade: failed steps (exit N); see the summary above`.
5. Press Enter to close the window.

If topgrade passed less than 6 hours ago, it does not run. To run it anyway, use `update --force`.

## Update only the dotfiles

```sh
chezmoi update
```

This pulls this repo, applies it, pulls every external, and asks whether to start topgrade. To skip topgrade without the question, use `chezmoi update --exclude=scripts`.

## Apply without a pull or upgrade

| Goal | Command |
| --- | --- |
| Apply every layer | `update --apply` |
| Apply the dotfiles | `chezmoi apply` |
| See what apply changes | `chezmoi diff` |
| Pull the externals only | `chezmoi apply --refresh-externals` |
| Pull one external | `chezmoi apply --refresh-externals ~/.config/<app>` |

## Upgrade packages only

Run `topgrade` (in this terminal) or `topgrade-window` (in a tmux window). Add `--force` to `topgrade-window` to skip the cooldown.

## Push local changes from every repo, then apply

```sh
dotsync
```

`dotsync` commits, rebases and pushes the layer repos and their own externals, then runs `update --apply`. For the ghq clones in `~/Code`, run `ghqsync`. To see the repos first, add `--list`.

## Update other machines

Push your changes. Then run `update` on each machine. There is no automatic sync.

For the update model, see [About init, apply and update](../explanation/updates.md).
