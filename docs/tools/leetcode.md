# LeetCode

The LeetCode CLI's local state directory, and the lc-elir helper that sends solutions to omp.

`~/.leetcode` is the state directory of a terminal LeetCode client, [night-slayer18/leetcode-cli](https://github.com/night-slayer18/leetcode-cli), invoked as `leetcode`. It is local to each machine: the repo no longer tracks it (it used to, as `dot_leetcode/`), so the CLI creates and rewrites ordinary files there and nothing shows up as a diff. The repo still ships the helper that feeds solution files to omp prompt commands.

| | |
| --- | --- |
| State | `~/.leetcode/`, local files, not managed by chezmoi |
| Packages | The CLI is not declared in `packages.yaml`; install it separately |
| Credentials | Encrypted file `~/.leetcode/credentials.v2.enc.json`, not the system keychain; see [Credentials](#credentials) |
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

`leetcode login` stores the session cookies in the system keychain by default, which the CLI cannot reach here ("Failed to access system keychain credentials"). fish's [`secrets.fish`](../shell/fish.md#secretsfish) sets two variables that switch it to its encrypted-file backend:

| Variable | Value | Effect |
| --- | --- | --- |
| `LEETCODECLI_CREDENTIAL_BACKEND` | `file` | Credentials go to `~/.leetcode/credentials.v2.enc.json` (AES-256-GCM, key derived with scrypt), mode 600 |
| `LEETCODECLI_MASTER_KEY` | a random key, age-encrypted in the repo with the other secrets | Encrypts and decrypts that file |

Both live in the encrypted file, so a machine without the [master password](../chezmoi/config.md#master-password) keeps the CLI's keychain default. The credentials file itself stays local: run `leetcode login` once per machine. With a different key the stored file cannot be read and the CLI asks to log in again. Only fish sets these; `leetcode` started from bash or zsh uses the keychain.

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

## lc-elir

`lc-elir [root]` picks LeetCode solution files with fzf and runs the omp `/leetcode-eli5` command on each one.

| | |
| --- | --- |
| Sources | `dot_local/bin/executable_lc-elir` (POSIX sh), `dot_config/fish/functions/lc-elir.fish` (fish port) |
| Targets | `~/.local/bin/lc-elir`, `~/.config/fish/functions/lc-elir.fish` |
| Needs | `fd`, `fzf`, `bat`, `omp` |

1. **Find candidates**

   `fd --type f '^\d+\..+\.(js|ts)$'` under `root` (default `.`) matches numbered problem files such as `1365.some-slug.js`.

2. **Pick**

   `fzf --multi` with prompt `eli5> `, showing the last three path segments (`--delimiter=/ --with-nth=-3..`). The right-hand 60% preview shows the first 40 lines through `bat --color=always --line-range=:40`.

3. **Run**

   For each selected file it prints a separator line, then runs `omp -p "/leetcode-eli5 <file>"`. It exits 1 if nothing was picked.

## omp commands

`lc-elir` runs the `/leetcode-eli5` omp command, which lives in `~/.omp/agent/commands/` and is not managed by this repo.
