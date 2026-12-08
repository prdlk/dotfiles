# SSH and GPG

The ssh config, the key pair, the GPG key, the YubiKey setup and the password store. The ssh files come from the [password store](#password-store); the GPG secret keys are age-encrypted in the repo ([Master password](init.md#master-password)).

## SSH

| Source | Target |
| --- | --- |
| `private_dot_ssh/private_config.tmpl` | `~/.ssh/config` (mode 0600), from the entry `ssh/config` |
| `private_dot_ssh/private_id_ed25519.tmpl`, `id_ed25519.pub.tmpl` | `~/.ssh/id_ed25519` (mode 0600), `~/.ssh/id_ed25519.pub`, from `ssh/id_ed25519`, `ssh/id_ed25519.pub` |

Each template is one `passRaw` call. Edit the config with `pass edit ssh/config`, then `pass git push` and `chezmoi apply`. The repo does not manage `known_hosts` or the agent socket. fish starts the agent ([30-ssh-agent.fish](fish.md#30-ssh-agentfish)). On Omarchy, `/etc/ssh/ssh_config.d/20-omarchy-keepalive.conf` sets `ServerAliveInterval 15`, `ServerAliveCountMax 3`, `ConnectTimeout 10`.

### Host goliath

| Option | Value | Reason |
| --- | --- | --- |
| `HostName` | goliath's Tailscale IPv4 address | Same address at home and away. The LAN DNS gives only IPv6. Get it with `tailscale ip -4` on goliath. |
| `HostKeyAlias` | `goliath` | Host keys stay under the short name |
| `User` | `prad` | |
| `IdentityFile` / `IdentitiesOnly` | `~/.ssh/id_ed25519` / `yes` | One key only |
| `ControlMaster` / `ControlPath` / `ControlPersist` | `auto` / `~/.ssh/cm-%C` / `10m` | One shared connection, kept 10 minutes |

### Hostinger VPSs

`root` over the public IPv4, with the key, `IdentitiesOnly` and the shared connection of goliath. Each server has tmux.

| Host | hPanel | Accent |
| --- | --- | --- |
| `prad-codes` | prad.codes (srv748236, KVM 2). Not `prad.codes`: that alias would catch git ssh to the Gitea host. | cyan |
| `rsshub` | rsshub (srv933705, KVM 4) | green |
| `srv669808` | srv669808.hstgr.cloud (KVM 8) | yellow |
| `srv751718` | srv751718.hstgr.cloud (KVM 4) | purple |
| `srv910053` | srv910053.hstgr.cloud (KVM 8) | red |

### Every host

`AddKeysToAgent yes`.

### ssh windows

On Omarchy, `SUPER + SHIFT + G` runs `ghostty-ssh goliath` (desktop layer): a Ghostty window that runs [`ssh-tmux goliath main`](scripts.md#ssh-tmux). `ghostty-ssh HOST [SESSION]` works for every host. The window glass and the remote tmux tabs use the [`host-accent`](scripts.md#host-accent) of the host.

## GPG

Key: `Prad Nukala <prad@nuka.la>`, ed25519 signing, cv25519 encryption subkey.

| | |
| --- | --- |
| Fingerprint | `AFBB6A3FA20C06F2B7A33EC92EBA475010000667` |
| Keygrips | `DC9050867E1D780385525FEA9F9996A2D82D1429` (primary, `[SC]`), `D037A10A313CF33FD304562D3BCF587D22043763` (subkey, `[E]`) |
| Packages | `gnupg`, `pass`, and the smartcard packages (`pcsclite` / `pcscd`, `ccid` / `libccid`, `scdaemon`, `yubikey-manager` / `ykman`, `pinentry-mac`). See [packages.yaml](data.md#packagesyaml). |

| Source | Target |
| --- | --- |
| `private_dot_gnupg/private_private-keys-v1.d/encrypted_private_<keygrip>.key.age` | `~/.gnupg/private-keys-v1.d/<keygrip>.key` (0600, in a 0700 directory) |
| `private_dot_gnupg/private_openpgp-revocs.d/encrypted_private_<fingerprint>.rev.age` | `~/.gnupg/openpgp-revocs.d/<fingerprint>.rev` |
| `private_dot_gnupg/private_gpg-agent.conf.tmpl` | `~/.gnupg/gpg-agent.conf` (rendered copy). See [Agent and smartcard](#agent-and-smartcard). |
| `private_dot_gnupg/scdaemon.conf` | `~/.gnupg/scdaemon.conf` (symlink). See [Agent and smartcard](#agent-and-smartcard). |
| Public key in [40-gpg-import](chezmoi-scripts.md#40-gpg-import) | The keyring, with ultimate ownertrust |

The `.key` files have no passphrase; the age encryption protects them. The repo does not manage the keyring, `trustdb.gpg`, `common.conf` or `random_seed`. To change the key, see [Manage secrets](../how-to/manage-secrets.md#change-the-gpg-key).

### Agent and smartcard

The YubiKey is a 5C Nano. It holds no keys yet: see [Move the GPG key to the YubiKey](../how-to/manage-secrets.md#move-the-gpg-key-to-the-yubikey).

| File | Setting | Effect |
| --- | --- | --- |
| `gpg-agent.conf` | `default-cache-ttl 43200`, `max-cache-ttl 43200` | A passphrase lasts 12 h at most, or until the agent restarts |
| `gpg-agent.conf` | `pinentry-program`, macOS only | Homebrew's `pinentry-mac`: `/opt/homebrew/bin` on arm64, else `/usr/local/bin`. Linux uses gnupg's pinentry. |
| `scdaemon.conf` | `disable-ccid` | scdaemon reaches the card through pcscd, not its own CCID driver, which takes the device for itself |
| `scdaemon.conf` | `pcsc-shared` | `ykman` can use the card while scdaemon has it open |

| OS | PC/SC |
| --- | --- |
| Arch | `pcsclite` and `ccid`. [10-packages](chezmoi-scripts.md#10-packages) enables `pcscd.socket`. |
| Ubuntu | `pcscd` and `libccid`; the package enables the socket. `scdaemon` is a separate package. |
| macOS | Built in. scdaemon is part of Homebrew's `gnupg`. |

gpg-agent caches a card PIN with no time limit, and the card stays verified until it is reset. [35-gpg-pin-expiry.fish](fish.md#35-gpg-pin-expiryfish) clears both every 12 h.

## Password store

| | |
| --- | --- |
| Path | `~/.password-store` |
| Repo | [prad.codes/env/password-store](https://prad.codes/env/password-store) (private), the external `.chezmoiexternals/password-store.toml`. See [Externals](externals.md). |
| Encrypted to | The GPG key (`.gpg-id`) |
| On a machine | Only with `data.secrets = true` ([Password store](init.md#password-store)) and git HTTPS credentials for prad.codes (`.chezmoitemplates/prad-codes-access`) |
| Change | `pass` commits in the store; push with `pass git push`. `chezmoi update` pulls it. |

| Entry | Rendered by | Target |
| --- | --- | --- |
| `api/inception`, `api/opencode-go`, `api/openrouter`, `api/cerebras`, `api/typesafe` | `dot_config/fish/conf.d/private_secrets.fish.tmpl` (`pass`) | `~/.config/fish/conf.d/secrets.fish`. See [secrets.fish](fish.md#secretsfish). |
| `ssh/id_ed25519`, `ssh/id_ed25519.pub`, `ssh/config` | `private_dot_ssh/*.tmpl` (`passRaw`) | [SSH](#ssh) |
| `atuin/key` | `private_dot_atuin/private_data/create_private_key.tmpl` (`passRaw`) | `~/.atuin/data/key`. See [atuin](atuin.md). |
| `omp/credentials` | [99-omp-auth](chezmoi-scripts.md#99-omp-auth) (`pass show`) | omp's database. See [omp](omp.md#credentials). |

The store also has older entries that the repo does not use: `atuin`, `cerebras`, `fastmail`, `gitea`, `jev`, `opencode`.

### pass-ready

`.chezmoitemplates/pass-ready` returns `yes` when all of these are true:

- `data.secrets` is true.
- `pass` is on `PATH`.
- `~/.password-store/.gpg-id` exists.
- `gpg --list-secret-keys` finds the key named on its first line (a secret key or a card stub).

Otherwise it is empty. Then `.chezmoiignore.tmpl` ignores every target rendered from pass, and 99-omp-auth does nothing. On a new machine the first apply clones the store and writes the GPG key, so the secrets come with the second apply.
