# Proposal

## Why

nixos-unstable currently ships Neovim 0.12.6. Neovim 0.13 is not released yet, and the user wants its features now. The nix-community `neovim-nightly-overlay` provides nightly builds as a Nixpkgs overlay. This is a temporary measure: once 0.13 reaches nixos-unstable, the flake should go back to the nixpkgs package.

## What Changes

- Add the `neovim-nightly-overlay` flake input (`github:nix-community/neovim-nightly-overlay`). Its own `nixpkgs` input is deliberately not made to follow ours, so the published binary cache keeps matching.
- Apply `inputs.neovim-nightly-overlay.overlays.default` in both entry points, so the unchanged `programs.neovim` in `modules/home/editor.nix` resolves to the nightly package:
  - `lib/mkHome.nix` (standalone home-manager): pass the overlay when importing nixpkgs.
  - `lib/mkNixos.nix` (NixOS hosts): set `nixpkgs.overlays`. `useGlobalPkgs` carries it into home-manager.
- Trust the nix-community binary cache on NixOS hosts (`modules/nixos/common.nix`), so nightly builds are substituted rather than compiled from source.
- Document the revert path (remove the input, the overlay lines, and the cache settings) for when 0.13 lands in nixpkgs.

## Capabilities

### New Capabilities

None.

### Modified Capabilities

- `editor-environment`: adds a requirement that the provisioned Neovim comes from the nightly overlay for as long as this change is in effect. Existing requirements (default editor, no writes to `~/.config/nvim`, native toolchain) are unchanged.

## Impact

- `flake.nix`, `flake.lock`: new input and lock entries (`neovim-nightly-overlay`, `neovim-src`, `flake-parts`, and the overlay's own `nixpkgs`).
- `lib/mkHome.nix`, `lib/mkNixos.nix`: overlay wiring.
- `modules/nixos/common.nix`: `extra-substituters` and `extra-trusted-public-keys` for `nix-community.cachix.org`.
- `modules/home/editor.nix`: expected to need no change. It is edited only if the overlay does not replace the default `programs.neovim.package`.
- Standalone home-manager machines (non-NixOS) need `--accept-flake-config` or an equivalent `nix.conf` entry to use the cache. This is documented, not automated.
- Non-goals: pinning to a specific nightly revision, changing the dotfiles-owned config in `~/.config/nvim`, and changing the `tree-sitter` CLI package.
- Risk: nightly builds can break the dotfiles' lazy.nvim, mason or tree-sitter setup. Rolling back `flake.lock` is the escape hatch.
