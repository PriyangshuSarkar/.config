# CLAUDE.md

This file provides guidance to Claude Code (claude.ai/code) when working with code in this repository.

## Repository Overview

This is a personal dotfiles repository managing configuration files for a macOS development environment. The repository uses Git for version control and follows conventional commit message standards (feat:, fix:, docs:, etc.).

## Architecture

### Shell Configuration Structure

The shell environment is split into modular components:

- **`shell/shell.sh`**: Cross-shell configuration (Bash/Zsh) that handles:
  - Shell detection and shell-specific setup
  - Editor mode (vi mode enabled)
  - PATH configuration
  - Completion systems (fzf, zoxide, starship)
  - Plugin loading for Zsh (autosuggestions, syntax highlighting, vi-mode)

- **`shell/aliases.sh`**: Loader that sources `shell/aliases/*.sh` and `shell/aliases/*/*.sh`
- **`shell/aliases/general.sh`**: Command aliases (lsd, bat, nvim) and system helpers
- **`shell/aliases/git/`**: Git helpers, one function per file:
  - `aliases.sh` - one-line wrappers (`ga`, `gs`, `gc`, `gl`, etc.)
  - `_helpers.sh` - shared internals (`_grun`, `_gfetch`, `_gin_repo`, `_gcurrent`, `_gbranches`, `_gconfirm`, ...)
  - `gsw.sh`, `gn.sh`, `gb.sh`, `gd.sh`, `gr.sh`, `gdel.sh`, `gp.sh`, `gsy.sh` (with its private helpers), `completion.sh`
  - `gsy` - branch sync that merges in the remote tracking branch and an optional extra branch; `--all` syncs every local branch

- **`shell/aliases/rex.sh`**: `rad`/`rkd` shell functions wrapping `rex do rad|rkd project=<name>`.

- **`rex/init.lua`**: Rex config (reload keybinding; loads `rex/projects.lua` via `require`). **`rex/projects.lua`** defines two custom actions, `rad` and `rkd` (Lua, `rex.action`). `rad` opens a project session (`ops`: api + web, `battery`: be + fe), building it first if missing: per project a `claude` tab with a minimised floating `nvim` pane, and a shell tab with a minimised floating pane running the dev server (`npm run start:dev` for api/be, `npm run dev` for web/fe). Floating panes restore full-window. `claude`, `nvim` and the dev server are typed into a shell (`initial_input`) rather than run as the pane program, so quitting one leaves a shell prompt instead of closing the pane. `rkd` kills a project session permanently. Both ask via a picker, or take `project=<name>` from the CLI. Sessions other than the action's own need `session.attach` before API calls (see `build` in the file).

### Neovim Configuration

LazyVim-based setup using lazy.nvim plugin manager:

- **Entry point**: `nvim/init.lua` loads `config.lazy`
- **Structure**: `nvim/lua/config/` contains core config (autocmds, keymaps, options)
- **Plugins**: `nvim/lua/plugins/` contains custom plugin configurations
- **Key plugins**: colorscheme, git integration, formatting, lualine


### Other Key Configurations

- **Starship prompt**: `starship.toml` (repo root) — ANSI terminal colors (inherits the Ghostty Catppuccin Mocha palette); initialized in `shell/shell.sh` (`starship init bash`/`zsh`)
- **LazyGit**: `lazygit/` — generic terminal colors (no custom theme)
- **Aerospace**: macOS window manager, `aerospace/aerospace.toml`
- **Global agent rules**: `agents/AGENTS.md` is the single source of truth for rules every agent follows (currently: run commands in Rex panes). `~/.agents/AGENTS.md` symlinks to it; `~/.claude/CLAUDE.md` and `~/.gemini/GEMINI.md` `@import` that path; `~/.codex/AGENTS.md` symlinks to it. Edit only `agents/AGENTS.md`.

## System Update Automation

**Script**: `shell/sysupdate.sh` - LaunchAgent-compatible automated update script

Runs with 10-minute timeout per operation and updates:

- Homebrew (update, upgrade, cleanup)
- Bun and npm global packages
- Neovim plugins (Lazy sync/update, Mason, MasonToolsUpdate, TSUpdate)
- Yazi packages

**Log location**: `~/Library/Logs/sysupdate.log` (overwritten on each run)

**Constraint**: `sysupdate.sh` runs unattended via LaunchAgent — it must not require interactive input or a TTY, and must use absolute paths (shell aliases are not available).

## Common Commands

### Git Workflow Functions

All custom Git functions are defined in `shell/aliases/git/`:

```bash
ga              # git add .
gs              # git status -sb
gc              # git commit (supports arguments)
gcx             # git-cz (uses git-cz if available via bun)
gca             # git commit --amend
gp [--all]      # git push (current branch, or every local branch with --all; failures are skipped, not fatal)
gu              # git reset --soft HEAD~1

# Branch operations
gsw <branch>                    # Fetch all, then switch to branch
gn <new-branch> [base-branch]   # Create new branch from base (default: origin/main)
gb [-a]                         # List branches (or all with -a)
gr <new-name> [old-name]        # Rename branch
gdel <branch>                   # Delete branch (prompts for force if needed)

# Branch syncing
gsy [--all] [extra-branch]  # Merge in origin/<current> and optional extra branch; --all syncs every local branch (aborts + continues past conflicts)

# Utilities
gl              # git log --oneline --graph --decorate --all
grl             # git reflog --decorate --color=auto
gd              # Show both unstaged and staged diffs
gstash / gstashp # git stash / git stash pop
```


### Rex sessions

```bash
rad ops          # Open the "ops" session, building it first if missing (omit the name for a picker)
rkd battery      # Kill the "battery" session (asks y/N in the shell, permanent)
```

Also available in the Rex command palette as "Open Project Session" / "Kill Project Session" (rkd asks to confirm there).

### System Maintenance

```bash
brewsync        # brew update && brew upgrade -g && brew autoremove -v && brew cleanup --prune=all -s -v
```

### Neovim Updates

Updates are automated via `sysupdate.sh`, but can be run manually:

```bash
nvim --headless "+Lazy! sync" "+Lazy! update" "+qall"
nvim --headless "MasonUpdate" "+qall"
nvim --headless "MasonToolsUpdate" "+qall"
nvim --headless "+TSUpdate" "+qall"
```

## Important Notes

- **Vi mode everywhere**: Shell and nvim use vi keybindings
- **Theme**: Catppuccin Mocha is the exclusive theme across all tools (ANSI-based tools inherit it from Ghostty) for visual consistency.
- **Shell compatibility**: `shell.sh` and the alias files must remain compatible with both Bash and Zsh; Zsh-only features are conditionally wrapped
- **Branch completions** (zsh and bash): `gsw`, `gdel`, `gn` autocomplete branch names via `_git_branch_completion`
- **Git commit style**: Must match [git-cz](https://github.com/streamich/git-cz) output exactly — see [Commit Message Rules](#commit-message-rules)
- **Preferred package managers**: bun (Node.js), brew (macOS packages)
- **Untracked directories**: `cursor/` and `ngrok/` are intentionally untracked; do not add them to git

## File Modification Guidelines

- **Shell scripts**: Keep `shell.sh` (env setup) and `aliases/` (functions/aliases) separate; don't merge them
- **Neovim plugins**: Add new plugins as separate files in `nvim/lua/plugins/`
- **Git functions**: New git helpers go in `shell/aliases/git/` (one file per non-trivial function; one-liners in `aliases.sh`) with an `echo` showing the command being run (existing style)
- **Shell script style**: Maintain existing comment block separators (`# ===`) and emoji usage

## Commit Message Rules

Every commit message must be exactly what [git-cz](https://github.com/streamich/git-cz) would produce (defaults from `lib/defaults.js` and `lib/formatCommitMessage.js`). Never use a type or emoji outside this table.

| Type | Emoji | Use for |
| --- | --- | --- |
| `feat` | 🎸 | A new feature |
| `fix` | 🐛 | A bug fix |
| `chore` | 🤖 | Build process or auxiliary tool changes |
| `docs` | ✏️ | Documentation only changes |
| `refactor` | 💡 | A code change that neither fixes a bug nor adds a feature |
| `style` | 💄 | Markup, white-space, formatting, missing semi-colons... |
| `perf` | ⚡️ | A code change that improves performance |
| `test` | 💍 | Adding missing tests |
| `ci` | 🎡 | CI related changes |
| `release` | 🏹 | Create a release commit |

**Layout** (every section except the header is optional):

```
<type>(<scope>): <emoji> <subject>

<body, wrapped at 72 columns>

BREAKING CHANGE: 🧨 <description>

✅ Closes: <issues, e.g. #123>
```

- **Header**: `type(scope): emoji subject` — one space after the colon, one space between emoji and subject. Omit the parentheses entirely when there is no scope (`feat: 🎸 add keymap`).
- **Subject**: imperative, present tense ("add", not "added"), no trailing period, 3–61 characters (64-character header budget minus the emoji and space), lowercase start.
- **Body**: blank line after the header; explain motivation and contrast with previous behavior; wrap at 72 columns.
- **Breaking changes**: blank line, then `BREAKING CHANGE: 🧨 ` followed by the description.
- **Issues**: blank line, then `✅ Closes: ` followed by the issue refs.
- Trailers required by the harness (e.g. `Co-Authored-By`, `Claude-Session`) go last, after a blank line.
- One logical change per commit; never invent types (`feat!`, `build`, etc.).
