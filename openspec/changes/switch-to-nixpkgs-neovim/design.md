# Design

## Context

The nightly overlay was wired in by the archived `use-neovim-nightly` change (commit 2f5d165): a flake input, the overlay in `lib/mkHome.nix` (standalone) and `lib/mkNixos.nix` (NixOS, reaching home-manager through `useGlobalPkgs`), and the nix-community cache in `modules/nixos/common.nix`. That change documented the revert path; this change follows it. See proposal.md for why it is blocked until `nixos-unstable` ships 0.13.

## Goals / Non-Goals

**Goals:**
- Remove every trace of the nightly overlay and its cache, leaving `programs.neovim` on the nixpkgs package.

**Non-Goals:**
- Changing channel, or touching `modules/home/editor.nix`.

## Decisions

- **Gate on the channel, not on a date.** Check `nixos-unstable#neovim-unwrapped.version` before applying; if still 0.12.x, stop. `nix flake update nixpkgs` is part of applying, so the lock moves to a revision with 0.13.
- **Remove the input by editing `flake.nix`, then `nix flake lock`** so the overlay's transitive lock nodes (`neovim-src`, `flake-parts`, `nixpkgs_2`) disappear with it. Keep `home-manager` and `nixpkgs` as they are besides the update.
- **Delete the cache settings entirely** rather than leaving them: nothing else uses the nix-community cache (only the Neovim comment references it), and extra trusted keys are a standing trust decision worth dropping.
  - *Alternative: keep the cache.* Rejected: no current user, and the proposal's own text called it temporary.
- **Replace rather than modify the spec requirement**, since the subject changes from "nightly builds" to "nixpkgs 0.13 or newer"; the cache requirement is removed outright.

## Risks / Trade-offs

- [`nixos-unstable` ships 0.13 only after this is applied by mistake] → the first task is the gate check and it stops the change otherwise.
- [nixpkgs 0.13.0 behaves differently from the nightly the dotfiles currently run against] → rollback via the previous `flake.lock`; the nightly overlay commit is in git history.
- [Standalone machines that added the nix-community cache to their `nix.conf` keep it] → harmless; not managed here.
