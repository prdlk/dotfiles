# SSH

`~/.ssh/config` with the goliath host, and the scripts behind ssh windows such as `SUPER + SHIFT + G`: plain ssh to goliath's tailnet address.

| | |
| --- | --- |
| Source | `private_dot_ssh/encrypted_private_config.age` (age-encrypted: the host addresses stay out of the public repo) |
| Target | `~/.ssh/config` (a decrypted copy, mode 0600; edit with `chezmoi edit ~/.ssh/config`) |
| Packages | none: `ssh` comes with the OS; `tailscale` is not installed by this repo |

`config` and the key pair `id_ed25519` / `id_ed25519.pub` are age-encrypted in the repo (`private_dot_ssh/encrypted_*`) and written only on machines that got the [master password](../chezmoi/config.md#master-password) at `chezmoi init`; elsewhere (the servers) they are left out. The addresses below are therefore only in the encrypted file. `known_hosts` and the agent socket are not managed. The agent comes from fish's [`30-ssh-agent.fish`](../shell/fish.md#30-ssh-agentfish). On Omarchy, keepalives come from `/etc/ssh/ssh_config.d/20-omarchy-keepalive.conf` (`ServerAliveInterval 15`, `ServerAliveCountMax 3`, `ConnectTimeout 10`).

## Host goliath

| Option | Value | Why |
| --- | --- | --- |
| `HostName` | goliath's Tailscale IPv4 address | The same address at home and away, with no DNS lookup. The LAN's DNS answers `goliath` with an IPv6 address only. Changes only if goliath is re-added to the tailnet (`tailscale ip -4` on goliath) |
| `HostKeyAlias` | `goliath` | Host keys stay filed under the short name already in `known_hosts` |
| `User` | `prad` | |
| `IdentityFile` / `IdentitiesOnly` | `~/.ssh/id_ed25519` / `yes` | Offers one key instead of trying every default |
| `ControlMaster` / `ControlPath` / `ControlPersist` | `auto` / `~/.ssh/cm-%C` / `10m` | One shared connection: later ssh, scp and git runs skip the handshake, and it stays up 10 minutes after the last one exits |

## Hostinger VPSs

The servers in [hPanel](https://hpanel.hostinger.com), as `root` over their public IPv4, with the same key, `IdentitiesOnly` and shared-connection settings as goliath. Each has tmux, so `ghostty-ssh <host>` (or the Sessions palette's SSH group) opens a window on it.

| Host | hPanel | Accent |
| --- | --- | --- |
| `prad-codes` | prad.codes (srv748236, KVM 2). Not `prad.codes`: that alias would also catch git's ssh to the Gitea host | cyan |
| `rsshub` | rsshub (srv933705, KVM 4) | green |
| `srv669808` | srv669808.hstgr.cloud (KVM 8) | yellow |
| `srv751718` | srv751718.hstgr.cloud (KVM 4) | purple |
| `srv910053` | srv910053.hstgr.cloud (KVM 8) | red |

## Every host

`AddKeysToAgent yes`: a key ssh uses is added to the agent in `$SSH_AUTH_SOCK`, so later connections, git and forwarding take it from there. fish loads `id_ed25519` into the agent at shell start anyway ([30-ssh-agent.fish](../shell/fish.md#30-ssh-agentfish)).

## ssh windows

On Omarchy, `SUPER + SHIFT + G` (the desktop layer's [Hyprland](https://prad.codes/env/omarchy-desktop/src/branch/main/docs/hyprland.md) and Umbriel binds) runs [`ghostty-ssh goliath`](https://prad.codes/env/omarchy-desktop/src/branch/main/docs/scripts.md#ghostty-ssh), a [Ghostty ssh window](https://prad.codes/env/omarchy-desktop/src/branch/main/docs/ghostty.md#ssh-windows) whose command is [`ssh-tmux goliath main`](../shell/scripts.md#ssh-tmux): `ssh -t goliath` attaching to goliath's tmux session `main` or creating it. Any host works the same way (`ghostty-ssh HOST [SESSION]`). [`host-accent`](../shell/scripts.md#host-accent) gives each host its own accent (goliath orange, others hashed onto cyberdream's non-blue accents): the window's glass is tinted with it, and the host's tmux, started over ssh, uses it for its tabs ([tmux](../terminal/tmux.md#window-tabs)).
