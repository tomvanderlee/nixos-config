## Why

The personal dotfiles repo is gaining a `claude/` stow package (`claude/.claude/CLAUDE.md`, `claude/.claude/settings.json`). On a fresh machine `~/.claude` does not exist when activation runs, so stow folds it: the whole `~/.claude` becomes a symlink into `~/dotfiles/claude/.claude`. Claude Code then writes its runtime state (history, sessions, projects, credentials, plugins) into the dotfiles git working tree. `~/.claude` must stay a real directory with only the two config files symlinked into it.

## What Changes

- Activation creates a short, fixed list of directories that must stay real (initially only `$HOME/.claude`) before the stow loop runs, so stow links individual files into them instead of folding the directory.
- Stow is still invoked as plain `stow` for every package; `--no-folding` is not added, so existing packages (nvim, ghostty, ...) are linked exactly as before.
- Existing directories are left untouched (`mkdir -p`).

## Capabilities

### New Capabilities
(none)

### Modified Capabilities
- `dotfiles-management`: gains a requirement that directories which must not be folded are pre-created before packages are stowed, with `.claude` as the first such directory.

## Impact

- **Affected code**: `modules/home/dotfiles.nix` (one `mkdir -p` line plus a comment inside `home.activation.dotfiles`, before the stow loop).
- **Not affected**: `users/tom.nix`, `lib/`, the existing stow/exclude logic, and the contents of the dotfiles repo.
- **Assumptions**: the `claude/` package is moved into the dotfiles repo by the user separately; until then the pre-created `~/.claude` is simply an empty real directory.
- **Non-goals**: global `--no-folding`, changing how any other package is linked, migrating an already-folded `~/.claude` on existing machines, running a home-manager switch as part of this change.
