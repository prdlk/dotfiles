# GitHub CLI

The `gh` config, the gh extensions, and the gh-dash config.

| | |
| --- | --- |
| Sources | `dot_config/gh/private_config.yml` (mode 0600 copy), `dot_config/gh-dash/config.yml` |
| Targets | `~/.config/gh/config.yml`, `~/.config/gh-dash/config.yml` |
| Extensions | `packages.shared.gh_extensions`, installed by [20-gh-extensions](chezmoi-scripts.md#20-gh-extensions) |

Authentication is per machine: run `gh auth login` once. The repo does not manage `hosts.yml` or the keyring.

## gh config

| Key | Value | Effect |
| --- | --- | --- |
| `git_protocol` | `https` | Clones over HTTPS; pushes go over SSH ([`pushInsteadOf`](git.md#other-settings)) |
| `editor`, `pager`, `browser` | Empty | From the environment (`EDITOR=nvim`) |
| `prompt` | `enabled` | |
| `prefer_editor_prompt` | `disabled` | |
| `color_labels`, `accessible_colors`, `accessible_prompter` | `disabled` | |
| `spinner` | `enabled` | |
| `aliases.co` | `pr checkout` | `gh co` |

## Extensions

| Extension | Command | Purpose |
| --- | --- | --- |
| `davidraviv/gh-clean-branches` | `gh clean-branches` | Delete local branches whose upstream is gone |
| `prdlk/gh-commit` | `gh commit` | AI commit helper (lazygit, `dotsync`, `ghqsync`) |
| `dlvhdr/gh-dash` | `gh dash` | PR, issue and notification dashboard |

## gh-dash

Start it with `gh dash` or lazygit <kbd>Ctrl</kbd>+<kbd>d</kbd> (files panel).

| View | Sections (filter) |
| --- | --- |
| PRs | My Pull Requests (`is:open author:@me`), Needs My Review (`is:open review-requested:@me`), Involved (`is:open involves:@me -author:@me`) |
| Issues | My Issues (`is:open author:@me`), Assigned (`is:open assignee:@me`), Involved (`is:open involves:@me -author:@me`) |
| Notifications | All, Created (`reason:author`), Participating, Mentioned, Review Requested, Assigned, Subscribed, Team Mentioned (`reason:<name>`) |

| Key | Value |
| --- | --- |
| `defaults.view` | `prs` |
| `defaults.preview` | `open: true`, `width: 0.45` |
| `defaults.prsLimit`, `issuesLimit`, `notificationsLimit` | `20` |
| `defaults.prApproveComment` | `LGTM` |
| `defaults.refetchIntervalMinutes` | `30` |
| `repo.branchesRefetchIntervalSeconds` / `prsRefetchIntervalSeconds` | `30` / `60` |
| `confirmQuit` | `false` |
| `showAuthorIcons`, `smartFilteringAtLaunch`, `includeReadNotifications` | `true` |
| `pager.diff` | `delta` |
| Hidden columns | PRs: `assignees`, `base`. Issues: `assignees`. |
| Key <kbd>T</kbd> (PRs) | `gh enhance -R {{.RepoName}} {{.PrNumber}}`. `gh enhance` is not in the managed list: install it yourself. |
