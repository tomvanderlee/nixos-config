# Proposal

## Why

Routine maintenance: the locked `nixpkgs` and `home-manager` revisions are from 2026-12-03 and 2026-12-07, and `pkgs/claude-desktop.nix` pins 18.35363.2 while Anthropic's apt index now lists 19.9903.1.

Neovim is deliberately excluded. Neovim 0.13.0 is released upstream, but `nixos-unstable` still ships 0.12.7, so the switch from the nightly overlay to nixpkgs waits for the separate `switch-to-nixpkgs-neovim` change.

## What Changes

- Update the `nixpkgs` and `home-manager` inputs in `flake.lock` (`nix flake update nixpkgs home-manager`).
- Leave `neovim-nightly-overlay` and its own locked inputs (`neovim-src`, `flake-parts`, the overlay's separate `nixpkgs`) untouched.
- Bump `pkgs/claude-desktop.nix` from 18.35363.2 to 19.9903.1, with both architecture hashes taken from the apt `Packages` index (hex SHA256 converted to SRI).
- **BREAKING**: none expected. Package updates can still change behaviour; the lock rollback is the escape hatch.

## Capabilities

### New Capabilities
(none)

### Modified Capabilities
(none)

This change declares `skip_specs: true`: no requirement changes. The existing "Claude Desktop is a pinned, hash-verified release" requirement is satisfied by the new pin.

## Impact

- **Affected code**: `flake.lock`, `pkgs/claude-desktop.nix`.
- **Not affected**: `flake.nix`, `lib/`, `modules/`, `lib/unfree-allowlist.nix`, the Neovim setup.
- **Assumptions**: "update all packages" means the flake inputs plus the one hand-pinned package in `pkgs/`. The latest apt entry (19.9903.1) is the one to pin.
- **Risks**: a newer nixpkgs can break evaluation or a build; a newer Claude Desktop .deb can need different libraries for `autoPatchelfHook`. Both are caught by `nix flake check` and a build of the activation package before committing.

## Non-goals

- Switching Neovim off the nightly overlay (see `switch-to-nixpkgs-neovim`).
- Running a home-manager or NixOS switch.
- Updating the dotfiles repo or `stateVersion` values.
