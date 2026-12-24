# SSH and GPG

The ssh config, the key pair and the GPG key. All secret files are age-encrypted. chezmoi writes them only with the age key ([Master password](init.md#master-password)); elsewhere they are ignored.

## SSH

| Source | Target |
| --- | --- |
| `private_dot_ssh/encrypted_private_config.age` | `~/.ssh/config` (mode 0600) |
| `private_dot_ssh/encrypted_private_id_ed25519.age`, `encrypted_id_ed25519.pub.age` | `~/.ssh/id_ed25519`, `~/.ssh/id_ed25519.pub` |

Edit the config with `chezmoi edit ~/.ssh/config`. The repo does not manage `known_hosts` or the agent socket. fish starts the agent ([30-ssh-agent.fish](fish.md#30-ssh-agentfish)). On Omarchy, `/etc/ssh/ssh_config.d/20-omarchy-keepalive.conf` sets `ServerAliveInterval 15`, `ServerAliveCountMax 3`, `ConnectTimeout 10`.

### Host goliath

| Option | Value | Reason |
| --- | --- | --- |
| `HostName` | goliath's Tailscale IPv4 address | Same address at home and away. The LAN DNS gives only IPv6. Get it with `tailscale ip -4` on goliath. |
| `HostKeyAlias` | `goliath` | Host keys stay under the short name |
| `User` | `prad` | |
| `IdentityFile` / `IdentitiesOnly` | `~/.ssh/id_ed25519` / `yes` | One key only |
| `ControlMaster` / `ControlPath` / `ControlPersist` | `auto` / `~/.ssh/cm-%C` / `10m` | One shared connection, kept 10 minutes |

### Host david

The Mac on the tailnet (macOS), by its Tailscale IPv4 address (`tailscale ip -4` on david), with the same options as goliath: `HostKeyAlias david`, `User prad`, the key with `IdentitiesOnly`, and the shared connection. Its [`host-accent`](scripts.md#host-accent) is aquamarine.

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

On Omarchy, `SUPER + SHIFT + G` (desktop layer) runs [`ghostty-ssh goliath`](scripts.md#ghostty-ssh): a Ghostty window that runs [`ssh-tmux goliath main`](scripts.md#ssh-tmux). `SUPER + SHIFT + D` does the same for david. `ghostty-ssh HOST [SESSION]` works for every host. The window glass and the remote tmux tabs use the [`host-accent`](scripts.md#host-accent) of the host.

## GPG

Key: `Prad Nukala <prad@nuka.la>`, ed25519 signing, cv25519 encryption subkey.

| | |
| --- | --- |
| Fingerprint | `AFBB6A3FA20C06F2B7A33EC92EBA475010000667` |
| Keygrips | `DC9050867E1D780385525FEA9F9996A2D82D1429` (primary, `[SC]`), `D037A10A313CF33FD304562D3BCF587D22043763` (subkey, `[E]`) |
| Packages | `gnupg`; `pass` (the password store in `~/.password-store`, not managed by this repo) |

| Source | Target |
| --- | --- |
| `private_dot_gnupg/private_private-keys-v1.d/encrypted_private_<keygrip>.key.age` | `~/.gnupg/private-keys-v1.d/<keygrip>.key` (0600, in a 0700 directory) |
| `private_dot_gnupg/private_openpgp-revocs.d/encrypted_private_<fingerprint>.rev.age` | `~/.gnupg/openpgp-revocs.d/<fingerprint>.rev` |
| Public key in [40-gpg-import](chezmoi-scripts.md#40-gpg-import) | The keyring, with ultimate ownertrust |

The `.key` files have no passphrase; the age encryption protects them. The repo does not manage the keyring, `trustdb.gpg`, `common.conf` or `random_seed`. To change the key, see [Manage secrets](../how-to/manage-secrets.md#change-the-gpg-key).
