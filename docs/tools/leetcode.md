# LeetCode

The LeetCode CLI's local state directory.

`~/.leetcode` is the state directory of a terminal LeetCode client, [night-slayer18/leetcode-cli](https://github.com/night-slayer18/leetcode-cli), invoked as `leetcode`. It is local to each machine: the repo no longer tracks it (it used to, as `dot_leetcode/`), so the CLI creates and rewrites ordinary files there and nothing shows up as a diff.

| | |
| --- | --- |
| State | `~/.leetcode/`, local files, not managed by chezmoi |
| Packages | The CLI is not declared in `packages.yaml`; install it separately |
| Credentials | The system keychain (GNOME Keyring, item `leetcode-cli/auth`); see [Credentials](#credentials) |
| Alias | `lc` = `leetcode` (fish, bash, zsh) |

```text
~/.leetcode/
  workspaces.json
  star-prompt.json
  version-cache.json
  workspaces/
    default/
      config.json
      collab.json
      timer.json
      snapshots/
```

A machine that applied the repo while it tracked the directory has symlinks there pointing into the removed `dot_leetcode/`; chezmoi does not clean them up. Replace each with a real file, from the last tracked copy (`git show c7ded29^:dot_leetcode/<file>`) or by deleting the link and letting the CLI recreate it.

## Credentials

`leetcode login` asks for the `LEETCODE_SESSION` and `csrftoken` cookies of a logged-in browser session and stores both in the system keychain through the Secret Service API (`org.freedesktop.secrets`), as the item `leetcode-cli/auth`. On Omarchy that is GNOME Keyring's `Default_keyring`, which has no password and is unlocked from login on, so nothing prompts. The item is local: run `leetcode login` once per machine, and `leetcode logout` removes it.

Both cookies are needed. Login only checks that the session works and saves an empty or blank `csrftoken` as it is; every later command then rejects the stored login with a misleading error:

| Backend | Error for a stored login without a csrf token |
| --- | --- |
| Keychain (default) | `Failed to access system keychain credentials.` |
| Encrypted file | `Stored encrypted credentials could not be decrypted. Run "leetcode login" again.` |

Neither means the keychain or the key is broken. Run `leetcode login` again and paste the `csrftoken` value (32 or more letters and digits) from DevTools → Application → Cookies → `leetcode.com`.

On a machine with no Secret Service (a container, a bare SSH session), `LEETCODECLI_CREDENTIAL_BACKEND=file` with `LEETCODECLI_MASTER_KEY=<secret>` switches the CLI to an encrypted file, `~/.leetcode/credentials.v2.enc.json`. The repo sets neither.

## Workspaces

`workspaces.json` lists one workspace, `default`, and marks it active.

**~/.leetcode/workspaces/default/config.json**

```json
{
  "workDir": "/home/prad/Code/github.com/prdlk/leetcode/work/1",
  "lang": "python3",
  "site": "leetcode.com",
  "editor": "nvim",
  "syncRepo": "https://github.com/prdlk/leetcode.git"
}
```

| Key | Value | Effect |
| --- | --- | --- |
| `workDir` | `~/Code/github.com/prdlk/leetcode/work/1` (absolute path in the file) | Where problem files are written. It sits inside the ghq checkout of the solutions repo, under `$GHQ_ROOT`. |
| `lang` | `python3` | Default solution language. |
| `site` | `leetcode.com` | Target site. |
| `editor` | `nvim` | Opens problems in [Neovim](neovim.md). |
| `syncRepo` | `https://github.com/prdlk/leetcode.git` | Repo that solutions sync to. |

The path is absolute, so on a machine with a different username or `$GHQ_ROOT`, set it with `leetcode config --workdir <path>`.

The other workspace files start empty: `collab.json` has `"session": null`, `timer.json` has no solve times and no active timer, and `snapshots/` is empty.

## Runtime state files

| File | Contents |
| --- | --- |
| `star-prompt.json` | Counter for the CLI's "star the repo" prompt: accepted-submission total, milestones already shown, submissions since the last prompt, timestamps, and a `dismissed` flag. |
| `version-cache.json` | Last update check time, latest known version, and whether it has breaking changes. |

The CLI rewrites these as it runs.
