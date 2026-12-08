# About externals

Some configs live in their own git repos: the Neovim config, two tmux plugins and the password store. chezmoi clones them as `git-repo` externals. The list is in [Externals](../reference/externals.md).

## Why separate repos

A config with its own repo has its own history, its own pull requests, and its own users. Other machines and other people can use prdlk/nvim without these dotfiles. A fork such as prdlk/tmux-palette-plugin must stay a normal git repo, so that upstream changes can merge into it.

A git checkout cannot be a symlink into the source tree. So an external is a real checkout in `$HOME`, and the source tree holds only the `.toml` declaration. You edit, commit and push in the checkout, for example in `~/.config/nvim`. There is nothing to commit in this repo.

Clones in `~/Code/github.com/prdlk/<app>` are ordinary clones of the same repos. `~/.config/<app>` is the one that chezmoi manages and that the tools read.

## When externals move

chezmoi can pull an external on every apply with `refreshPeriod`. No external here sets it. The reasons:

- `chezmoi apply` must be fast and must not change code that you did not ask for.
- All machines must move to the same commits at the same time. A pull on a timer would give different machines different commits.

So `chezmoi apply` only clones a missing external. `chezmoi update` pulls all of them through [05-externals](../reference/chezmoi-scripts.md#05-externals).

## Why --ff-only --no-rebase

Every pull uses `--ff-only --no-rebase`. `--ff-only` refuses a merge commit when the checkout has local commits. The checkout then stays as it is, with a warning, and the rest of the update continues. `--no-rebase` overrides the user setting `pull.rebase=true`. With that setting, a pull refuses a checkout with uncommitted changes, and that failure once stopped the whole apply.

## A config in the way

On a new machine, `~/.config/nvim` can already exist (a config made by hand, for example). chezmoi cannot clone into it, and the apply stops. To keep the apply free of questions, `chezmoi init` asks first. You can replace the directory (init keeps a `.bak-<time>` copy), or keep it and skip the external.

## Private externals

A server without GitHub credentials cannot clone a private repo, and a failed clone would stop the apply. So `.chezmoidata/externals.yaml` has a list of private externals, and machines without GitHub HTTPS credentials ignore them. At the moment, the list is empty. The omp config was the only private external. It is now local in this repo, and its credentials are in the password store (see [omp credentials](secrets.md#omp-credentials)).

The password store is private too, but on prad.codes, not GitHub, and most machines do not want it. So it has its own condition: the init answer `data.secrets` and prad.codes credentials. See [Which machines get secrets](secrets.md#which-machines-get-secrets).
