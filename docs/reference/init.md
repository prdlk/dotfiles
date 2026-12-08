# install.sh and chezmoi init

The bootstrap script, the six `chezmoi init` steps, and the config file that `chezmoi init` writes.

## install.sh

`install.sh` is a POSIX `sh` script at the repo root. `.chezmoiignore.tmpl` lists it, so chezmoi never writes it to `$HOME`. The docs workflow also publishes it at `https://dots.prd.lk/install.sh` and `https://dots.prd.lk/install` (the same file).

```sh
curl -fsSL https://dots.prd.lk/install.sh | sh
sh -c "$(curl -fsSL https://dots.prd.lk/install.sh)" -- --promptChoice 'Install=slim'
sh install.sh [chezmoi init arguments…]   # from a checkout
```

| Input | Effect |
| --- | --- |
| Arguments | Go to `chezmoi init` without change. No argument has a special meaning (`--ssh` included). |
| `DOTFILES_REPO` | The repo to clone. Default: `https://github.com/prdlk/dotfiles.git`. |

The script does these steps:

1. It puts `~/.local/bin` first on `PATH` for the run.
2. It looks for `chezmoi` on `PATH`. If chezmoi is missing, it gets the official installer from `https://get.chezmoi.io` with `curl` (else `wget`) and installs the latest chezmoi into `~/.local/bin`.
3. If stdin is not a terminal (`curl … | sh`) and `/dev/tty` exists, chezmoi reads from `/dev/tty`. Then init can ask its questions.
4. If `~/.local/share/chezmoi/.git` exists, it runs `chezmoi apply`. It does not pull, and it ignores the arguments.
5. Otherwise it runs `chezmoi init --apply <arguments> <repo>`.

If `curl` and `wget` are both missing, the script stops with exit 1 and `install.sh: need curl or wget to install chezmoi; install the curl package first`. chezmoi has a built-in git, so the script needs no other tool on macOS, Arch or Ubuntu.

## Init steps

`.chezmoi.toml.tmpl` runs these steps in this order. `chezmoi apply` asks nothing.

| Step | Runs | Stored in |
| --- | --- | --- |
| 1. [Master password](#master-password) | While `~/.config/chezmoi/key.txt` is missing or is not the identity of `age.recipient` | `~/.config/chezmoi/key.txt` |
| 2. [Install](#install) | Once per machine | `data.install` |
| 3. [Password store](#password-store) | Once per machine | `data.secrets` |
| 4. [Existing configs](#existing-configs) | Once per external target that is in the way | `[data.replace]` |
| 5. [sudo](#sudo) | First init only | — |
| 6. [fish login shell](#fish-login-shell) | Every init; no question | The user database |

Steps 1, 5 and 6 need a terminal (`/dev/tty`). Without one, they do nothing. Steps 2 and 3 then need arguments: `--promptChoice 'Install=full'` or `--promptChoice 'Install=slim'`, and `--promptBool 'Password store=true'` or `--promptBool 'Password store=false'`.

### Master password

- The template reads the password from `/dev/tty` (no echo). It decrypts `key.txt.age` with `chezmoi --no-tty age decrypt --passphrase --output ~/.config/chezmoi/key.txt key.txt.age`, then sets mode 600.
- There are three tries. A wrong password prints `✗ Wrong password; try again (N left).`; the third wrong password prints `✗ Wrong password.`.
- A correct password prints `✓ Password accepted; secrets unlocked.`.
- Any other decrypt error (for example, a damaged `key.txt.age`) is printed, and the step skips the secrets.
- A key that is not the identity of `age.recipient` moves to `key.txt.stale`, and the step asks again. This prevents the apply error `incorrect identity for recipient block`.
- Enter alone, three wrong tries, or no terminal skip the secrets. Then `.chezmoiignore.tmpl` ignores every `encrypted_` target (the GPG secret keys), and the next `chezmoi init` asks again. Without the GPG key, pass cannot decrypt, so the [password store](#password-store) secrets are left out too.

### Install

`promptChoiceOnce`: asked once per machine. `chezmoi init --prompt` asks again.

| Choice | Installs |
| --- | --- |
| `full` | Everything in [`packages.yaml`](data.md#packagesyaml) |
| `slim` | All but `packages.shared.cargo` (no rustup, no crates). For servers. |

Two other conditions apply to every choice. A machine without GitHub HTTPS credentials skips the private externals. A machine without the age key skips the encrypted files.

### Password store

`promptBoolOnce "Password store"`: asked once per machine. The default is no. `chezmoi init --prompt` asks again.

| Answer | Effect |
| --- | --- |
| `true` | chezmoi clones the [password store](ssh-and-gpg.md#password-store) to `~/.password-store` (only with git HTTPS credentials for prad.codes) and renders the secrets from it once [`pass-ready`](ssh-and-gpg.md#pass-ready) is `yes` |
| `false` | No clone, no question about `~/.password-store` in step 4, no `pass` call. The fish API keys, the ssh files, the atuin key and the omp credentials are not written. |

### Existing configs

For each `git-repo` external whose target exists and is not a git checkout, init asks `Replace <target> with <url> (old copy kept as <target>.bak-<time>)`. The default is yes. Private externals are not asked about without GitHub HTTPS credentials.

| Answer | Effect at the next apply |
| --- | --- |
| `true` | [05-externals](chezmoi-scripts.md#05-externals) moves the target to `<target>.bak-<YYYYmmdd-HHMMSS>` and clones the repo. |
| `false` | `.chezmoiignore.tmpl` ignores the target. chezmoi skips that external. |

A target that comes into the way after init stops the apply with a request to run `chezmoi init` again.

### sudo

On the first init only (no `data.install` yet), init runs `sudo -v`. Then [10-packages](chezmoi-scripts.md#10-packages) does not ask for the password during the apply. The step does nothing as root, without `sudo`, when sudo needs no password, or without a terminal.

### fish login shell

The step does nothing when fish is installed and the login shell is fish. It reads the login shell from `getent passwd` (Linux) or `dscl . -read /Users/$USER UserShell` (macOS). Otherwise it does these steps:

1. It installs fish if fish is missing:

   | OS | Command |
   | --- | --- |
   | Arch | `pacman -S --needed --noconfirm fish` |
   | Ubuntu | Adds `ppa:fish-shell/release-4` (if no `fish-shell` source is in `/etc/apt/sources.list.d`), then `apt-get install -y fish` |
   | Debian | `apt-get install -y fish` |
   | macOS | `brew install fish`. If Homebrew is missing, the step installs it first with the official non-interactive installer. |

2. It adds the fish path to `/etc/shells` if the path is not there. `chsh` accepts only listed shells.
3. It runs `chsh -s <fish> <user>`, with `sudo` unless it runs as root.

Progress lines go to `/dev/tty`. Success prints `✓ Login shell is now <fish>; new logins and tmux sessions use it.`. A failure prints a `✗` line, then `fish not set up; run chezmoi init again to retry.`, and init continues. Without a terminal, the step prints one line to stderr and does nothing.

## Config file

`chezmoi init` renders `.chezmoi.toml.tmpl` to `~/.config/chezmoi/chezmoi.toml`:

```toml
mode = "symlink"
encryption = "age"

[age]
    identity = "~/.config/chezmoi/key.txt"
    recipient = "age1v6j26xeydxgn5vtv2unjszd5aq6a0l6s50plc6x539u95usmhyeqxcup96"
    useBuiltin = true

[data]
    install = "full"
    secrets = true

[data.replace]
    "<path>" = true
```

| Setting | Effect |
| --- | --- |
| `mode = "symlink"` | Plain files become symlinks into the source. See [Symlink mode](../explanation/symlink-mode.md). |
| `encryption = "age"` | `chezmoi add --encrypt` and `encrypted_` files use age. |
| `age.identity` | The private key. Step 1 writes it. Never committed in plain text. |
| `age.recipient` | The public key. Safe to publish. |
| `age.useBuiltin = true` | chezmoi's built-in age. The `age` binary is not necessary. |
| `data.install` | Step 2. |
| `data.secrets` | Step 3. |
| `data.replace` | Step 4: `"<path>" = true` (replace) or `false` (keep). |

The git name and email come from `.chezmoidata/user.yaml`. Init does not ask for them. For all template data, see [Data files](data.md).
