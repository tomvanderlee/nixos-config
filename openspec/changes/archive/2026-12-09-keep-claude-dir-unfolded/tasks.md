# Tasks

## 1. Pre-create unfolded directories

- [x] 1.1 In `modules/home/dotfiles.nix`, add `$DRY_RUN_CMD mkdir -p "$HOME/.claude"` with a one-line comment (stow folds when the target dir is missing) before the stow loop in `home.activation.dotfiles`; verify with `nix fmt` (no further diff) and `nix flake check`
- [x] 1.2 Verify `openspec validate keep-claude-dir-unfolded` passes

## Workflow follow-up

- Sync the delta spec into `openspec/specs/dotfiles-management/spec.md`, then archive the change.
- No home-manager switch; the user runs it after moving the files into the dotfiles repo.
