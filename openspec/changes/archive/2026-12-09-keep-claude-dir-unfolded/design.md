# Design

## Context

`home.activation.dotfiles` in `modules/home/dotfiles.nix` runs `stow -d ~/dotfiles -t $HOME <pkg>` for every top-level package. Stow folds when a target directory is missing: it symlinks the whole directory instead of the files inside. See proposal.md for why this is a problem for `~/.claude`.

## Goals / Non-Goals

**Goals:**
- `~/.claude` is a real directory after the first activation on a fresh machine.

**Non-Goals:**
- A configurable option for the pre-created directories.
- Repairing an already-folded `~/.claude` on existing machines.

## Decisions

- **Pre-create with `mkdir -p "$HOME/.claude"` before the stow loop.** Stow only folds when the target directory is missing, so an existing real directory makes it link the files individually. The line goes inside the `[ -d "$DOTFILES_DIR" ]` guard, after the clone, and uses `$DRY_RUN_CMD` like the other mutating commands.
  - *Alternative: `--no-folding` on every stow call.* Rejected: it changes the link layout of every existing package (nvim, ghostty, ...).
  - *Alternative: `--no-folding` only for the `claude` package.* Rejected: needs a per-package special case in the loop, where one `mkdir` is enough.
- **No Nix list yet.** A single hard-coded line is enough for one directory. Introduce a list when a second directory needs it.

## Risks / Trade-offs

- [`~/.claude` is created even when the dotfiles repo has no `claude/` package] → Harmless: Claude Code creates the directory itself anyway.
- [Existing machines where `~/.claude` is already a folded symlink] → Out of scope; `mkdir -p` succeeds on the symlink and stow keeps its current state.
