# Dotfiles

Hello! Welcome to where I store my configuration files!

## How to import the files

1. Clone the repo: `git clone git@github.com:GMadorell/dotfiles.git ~/.dotfiles`
2. Install [RCM](https://github.com/thoughtbot/rcm): `brew tap thoughtbot/formulae && brew install rcm`
3. Preview the links with `RCRC=~/.dotfiles/rcrc lsrc -I rcrc`.
4. Install the links and select this repo's RCM settings with `RCRC=~/.dotfiles/rcrc rcup -I rcrc`.

To track a new file/dir, move it into this repo and symlink it back with `mkrc $PATH` (add `-U` to
link it undotted, e.g. `bin` -> `~/bin` per `UNDOTTED` in `rcrc`), then re-run `rcup`. `EXCLUDES` in
`rcrc` lists paths `rcup` should skip.

By default `rcup` mirrors a directory's structure and symlinks each file individually (so new files
added on either side need a re-run of `rcup` to pick up). To make an entire directory sync as a single
symlink instead — new files added on either side show up immediately, no re-run needed — add its name
to `SYMLINK_DIRS` in `rcrc` (e.g. `config/nvim`, see `nvim` entry).

Some configuration files need extra work though!

### Zsh

`~/.zshrc` forwards to [`config/zsh/init.zsh`](config/zsh/init.zsh). The `zsh` entry in
`SYMLINK_DIRS` makes `rcup` link the whole directory at `~/.config/zsh`, so new module
files appear there without rerunning `rcup`.

Install Oh My Zsh first. Antidote requires Zsh 5.4.2+ and Git 2.29+. On macOS or
Linux, install and verify the [pinned plugins](config/zsh/plugins.txt) after
`rcup` or a pin change.

```sh
zsh ~/.config/zsh/install-plugins.zsh && zsh -ic 'whence -w zvm_init'
```

New shells load plugins locally. Without the generated loader, Escape still works
with Zsh’s built-in vi mode. See the [Zsh configuration guide](config/zsh/AGENTS.md).

### Codex and Claude Code

`rcup` installs the shared global [AGENTS.md](codex/AGENTS.md) as
`~/.codex/AGENTS.md` and `~/.claude/CLAUDE.md`. This checkout has its own
[AGENTS.md](AGENTS.md), which [CLAUDE.md](CLAUDE.md) imports.

- Put global skills in `agents/skills/<name>/SKILL.md`. Add a relative symlink at
  `claude/skills/<name>` pointing to `../../agents/skills/<name>`. Run `rcup` to
  link the new skill into `~/.agents/skills`, which Codex reads. Claude reads it
  through the existing `~/.claude/skills` link. The `checkpoint` and `handoff`
  skills use this layout.
- Put repo-only skills in `.agents/skills/<name>/SKILL.md`. Link them from
  `.claude/skills/<name>` as shown by `zsh-config`. Other agents can use the same
  skill source if they support the [Agent Skills format](https://agentskills.io/specification).
  For hosted sessions, make the skill available through the checked-out project or the
  service's skill installation.
- Use `name` and `description` in shared skill frontmatter, and keep supporting
  files relative to the skill directory. Keep credentials, account details, private
  paths, and session output out of tracked files.
- To restore third-party skills, link the hidden lock file with
  `rcup agents/.skill-lock.json`, then run `skills_restore`. To add a third-party
  skill, use `npx skills add <owner/repo> -s <skill> -g -a claude-code -a codex`.
  Track its lock entry and ignore the installed copy under `claude/skills/<skill>`.

Portable Claude Code settings live in [claude/settings.json](claude/settings.json).
Register private marketplaces in the local Claude installation. Codex's active
configuration lives in `~/.codex/config.toml`. Merge the top-level
`project_doc_max_bytes` setting and the `[tui]` keys from
[codex/config.example.toml](codex/config.example.toml) into it. The larger
project instruction limit lets Codex load the full Firstmate `AGENTS.md`.
The footer shows the available usage limits once Codex has fetched them. Use
`/status` for the context window size, token counts, and limit reset times.

### Brew
Execute `brew bundle install Brewfile`, or `brew bundle dump` for exporting.

### Terminal (wezterm + herdr)

`config/wezterm/` is the outer shell and `config/herdr/` the multiplexer that runs inside it. Both use
the same keymap vocabulary, so only the leader differs:

| layer | leader | owns |
| --- | --- | --- |
| wezterm | `opt + space` | window, panes (fallback when herdr isn't running) |
| herdr | `ctrl + space` | panes, tabs, workspaces, worktrees |
| nvim | `space` | buffers, splits |

The vocabulary: **`hjkl` = direction**, **letter = verb** (`n` new, `x` close, `r` rename, `f` find,
`z` zoom), **modifier = tier** (bare = pane, `ctrl` = tab, `alt` = workspace, `ctrl+alt` = window).

wezterm hides its tab bar by default since herdr draws its own chrome — `<leader> b` toggles it back
along with the status line. Validate herdr's keymap after editing with `herdr server reload-config`
(reports `applied` / `partial` plus per-binding diagnostics).

`herdr-sleep` waits for both Claude Code and Codex sessions to stop working.

Smart Notify sends macOS alerts for local Herdr sessions. A click selects the
WezTerm workspace and pane that launched that Herdr server, then focuses the
agent on its original Herdr socket. Alerts name the agent and workspace and
show the pane label or terminal title when available. A workspace-colored
badge distinguishes completed work from requests for input.

For a remote Herdr session, add a machine-local `~/.config/herdr/remote-notify.json`
with `{"target":"my-ssh-alias","workspace":"my-remote-workspace"}`. Use the same
SSH target as `herdr --remote`, with the remote default Herdr session. Run `rcup`
and load `~/Library/LaunchAgents/com.gmadorell.herdr-remote-notify.plist` as shown
below. The watcher subscribes to live Herdr status events over a private SSH
tunnel, including when the WezTerm view is detached. It reconnects after
connection loss and skips offline events. For Coder SSH aliases, the watcher
and notification clicks disable workspace autostart. Click an alert to reuse
or reopen the remote Herdr view in the configured workspace and focus the agent.
Remote banners show the agent type and status. Workspace names, task labels, and terminal
titles stay out of Notification Center. Clicks use an owner-private Unix socket and the
watcher's existing SSH tunnel. A detached view attaches before selecting the pane.
Watcher errors go to `~/.local/state/herdr-remote-notify.log`.

### Better touch tool
Import inside the program (click on manage presets for exporting / importing).

#### Fixing a shortcut macOS steals (e.g. wezterm's Cmd+Ctrl+D)

**Problem:** macOS sometimes hijacks a shortcut before the app ever sees it.
Example: `Cmd+Ctrl+D` = "Look Up in Dictionary". Turning that off in System
Settings does NOT fix it — it's a different, hidden setting. No app can win
against this.

**Fix:** use BTT to grab the shortcut first, then redirect it to a free one.

Steps:
1. BTT Preferences → Keyboard
2. Scope it to one app only (e.g. WezTerm), so nothing else breaks
3. New Shortcut → record the stolen combo (e.g. `Cmd+Ctrl+D`)
4. Action → "Keyboard Shortcuts" → "Send Keyboard Shortcut" → pick a free combo (e.g. `Cmd+Ctrl+9`)
5. Bind the app to that free combo instead

Example previously set up: `Cmd+Ctrl+D` → `Cmd+Ctrl+9` for wezterm (pane move
right). No longer needed — wezterm now routes everything through its `opt+space`
leader, which macOS doesn't touch — but the BTT rule is kept as a worked example.

⚠️ After adding a rule like this, re-export the BTT preset
(`better-touch-tool/Skabed.bttpreset`) or it's lost from this repo.

### Iterm2
Thanks to: http://stratus3d.com/blog/2015/02/28/sync-iterm2-profile-with-dotfiles-repository/
```
# Specify the preferences directory
defaults write com.googlecode.iterm2.plist PrefsCustomFolder -string "~/.dotfiles/iterm2"
# Tell iTerm2 to use the custom preferences in the directory
defaults write com.googlecode.iterm2.plist LoadPrefsFromCustomFolder -bool true
```

### Video defaults
Run `bin/macos_video_defaults` once.

### SSH file previews

Run from a local Mac terminal, using an alias from your SSH config.

```sh
ssh-preview 'dev-box:/tmp/build report.html'
ssh-preview 'dev-box:/tmp/screenshot.png'
```

The command copies one file over SSH. HTML opens in your default browser, and images open in their
associated app. Use trusted HTML reports since local pages can still make network requests. For reports
with sibling assets, copy the full folder. For live remote apps, use SSH port forwarding.

Previews stay in private temporary folders so you can reload them. To discard them, run
`open "$(getconf DARWIN_USER_TEMP_DIR)"` and trash the `ssh-preview.*` folders you no longer need.

### IINA
Key bindings: `Library/Application Support/com.colliderli.iina/input_conf/` (synced via `rcup`).
Playback prefs: run `bin/iina_defaults`. It also points IINA at `~/.config/mpv` (`config/mpv`, linked by `rcup`),
whose `scripts/pick-tracks` plays files that have Japanese audio in Japanese with full English subs (skipping
Signs-only/dub-sync tracks). Tests: `luajit config/mpv/scripts/pick-tracks/choose_test.lua`; real files:
`config/mpv/scripts/pick-tracks/e2e_test.sh FILE...` (needs `brew install mpv`).

### Cronjobs
Scripts meant to run on a schedule live in `bin/cronjobs/`, symlinked undotted into `~/bin/cronjobs/`
(see `UNDOTTED` above).

The actual schedule is kept in the `crontab` file at the repo root (excluded from `rcup`, since crontab
isn't something you symlink into) — entries point at `~/bin/cronjobs/*`, e.g.:
```
0 * * * * /Users/gmadorell/bin/cronjobs/brew_maintenance >>/tmp/crontab_stdout.log 2>>/tmp/crontab_stderr.log
```

- Install it: `crontab crontab`
- Edit it: `crontab -e`, then back up with `crontab -l > crontab`

### Raycast
Script Commands: `bin/raycast/`. Once: Raycast Preferences → Extensions → Script Commands →
Add Script Directory → `~/bin/raycast`.

Copy an absolute remote path or a `file:///` link, then run **Preview Remote File** from Raycast
search. If the clipboard has no supported path, paste it into the dialog that opens.

Copy an absolute or `~/` remote path, run **Copy Remote File** to keep the remote original or
**Import Remote File (Move & Remove)** to remove it after verifying the local copy, then choose a
destination folder. Both commands preserve the filename and save the file with owner-only
permissions. If the destination name is already taken, choose a different folder.

All three commands use the SSH target from `~/.config/herdr/remote-notify.json`. To choose a different
target or set one without Herdr, put your SSH alias on one line in `~/.config/ssh-preview/host`.
Run SSH from a terminal first if the host needs an interactive authentication or host-key prompt.

### LaunchAgents
Per-user background jobs live in `Library/LaunchAgents/` and are symlinked into `~/Library/LaunchAgents/`
by `rcup` (`Library` is listed in `UNDOTTED`, so it does not become `~/.Library`).

- `com.gmadorell.kdeconnect-supervisor` — runs `bin/kdeconnect_supervisor` every 60s. KDE Connect's
  daemon dies on its own and cannot recover ([bug 463636](https://bugs.kde.org/show_bug.cgi?id=463636)),
  which silently breaks phone -> mac transfers; the supervisor detects that and relaunches the app.
  Logs to `~/.local/state/kdeconnect-supervisor/supervisor.log`.

- Load: `launchctl bootstrap gui/$UID ~/Library/LaunchAgents/<label>.plist`
- Unload: `launchctl bootout gui/$UID/<label>`
- Reload after editing a plist: bootout, then bootstrap again.
