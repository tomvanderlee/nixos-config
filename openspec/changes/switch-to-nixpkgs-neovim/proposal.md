# Proposal

## Why

The `use-neovim-nightly` change was explicitly temporary: it provisions Neovim from `neovim-nightly-overlay` until 0.13 reaches nixpkgs. Neovim 0.13.0 was released upstream on 2026-12-09 and is in nixpkgs `master` and `nixos-unstable-small`, but `nixos-unstable` (the branch this flake follows) still ships 0.12.7 as of 2026-12-14. Once `nixos-unstable` has 0.13, the overlay, its flake input and the extra binary cache are dead weight and should be removed.

**This change is blocked until `nixos-unstable` ships Neovim 0.13.** It is written now so it is ready to apply.

## What Changes

- Gate: apply only after `nix eval --raw github:nixos/nixpkgs/nixos-unstable#neovim-unwrapped.version` prints 0.13 or newer.
- Remove the `neovim-nightly-overlay` input from `flake.nix` and its lock entries (`neovim-nightly-overlay`, `neovim-src`, `flake-parts` and the overlay's own `nixpkgs`).
- Remove the overlay from `lib/mkHome.nix` (the `overlays` list and its comment) and from `lib/mkNixos.nix` (the `nixpkgs.overlays` line and its comment).
- Remove the nix-community cache settings (`extra-substituters`, `extra-trusted-public-keys`) from `modules/nixos/common.nix`; they only existed for the nightly build.
- Update `nixpkgs` in `flake.lock` to a revision that has Neovim 0.13, so `programs.neovim` in `modules/home/editor.nix` (unchanged) resolves to the nixpkgs package.
- Replace the `editor-environment` requirements about nightly builds and the binary cache with one saying Neovim comes from nixpkgs at 0.13 or newer.
- **BREAKING**: none for users; `nvim` stays on the 0.13 line. The `--accept-flake-config` note for standalone machines no longer applies.

## Capabilities

### New Capabilities
(none)

### Modified Capabilities
- `editor-environment`: the requirement "Neovim is provisioned from nightly builds" is replaced by one requiring the nixpkgs-provided Neovim at 0.13 or newer; "Nightly builds are fetched from the binary cache on NixOS hosts" is removed.

## Impact

- **Affected code**: `flake.nix`, `flake.lock`, `lib/mkHome.nix`, `lib/mkNixos.nix`, `modules/nixos/common.nix`.
- **Not affected**: `modules/home/editor.nix` (still `programs.neovim` with `sideloadInitLua`), the dotfiles-owned `~/.config/nvim`, the `tree-sitter` package.
- **Assumptions**: nothing else relies on the nix-community cache (grep shows only the Neovim comment and settings in `modules/nixos/common.nix`). `nixos-unstable` will get 0.13.x without a further flake input change.
- **Risks**: 0.13.0 from nixpkgs may differ slightly from the nightly build the dotfiles currently run on; the previous lock is the rollback.

## Non-goals

- Changing the nixpkgs channel (for example to `nixos-unstable-small`), which was considered and declined.
- Touching the dotfiles-owned Neovim configuration.
- The routine input update, which is the separate `update-flake-inputs-and-claude-desktop` change.
