# Design

## Context

Neovim is configured in `modules/home/editor.nix` through `programs.neovim` with the default package (`pkgs.neovim-unwrapped`, 0.12.6 on the current nixos-unstable lock). That module is shared by both entry points: `lib/mkNixos.nix` (home-manager NixOS module with `useGlobalPkgs = true`) and `lib/mkHome.nix` (standalone, which builds its own `pkgs` via `import inputs.nixpkgs`). The flake currently has only `nixpkgs` and `home-manager` inputs. See proposal.md for motivation.

`github:nix-community/neovim-nightly-overlay` exposes `overlays.default` and per-system `packages.{default,neovim,...}` for x86_64/aarch64 on Linux and Darwin, and its flake declares the nix-community cachix as a `nixConfig` cache.

## Goals / Non-Goals

**Goals:**
- Nightly Neovim everywhere the shared profile is used, with no per-module plumbing.
- Easy, mechanical removal when 0.13 is in nixpkgs.

**Non-Goals:**
- Pinning a specific nightly revision (the lock file already does that).
- Any change to the dotfiles-owned Neovim config or the `tree-sitter` CLI.

## Decisions

**Overlay in the two entry points, not an explicit `programs.neovim.package`.**
Applying `overlays.default` makes `pkgs.neovim-unwrapped` the nightly build, so `modules/home/editor.nix` stays untouched and still works with the NixOS and standalone paths. The alternative, `programs.neovim.package = inputs.neovim-nightly-overlay.packages.${system}.default`, would need `inputs` passed into home-manager modules via `extraSpecialArgs`, which neither entry point does today. Fallback: if the overlay does not replace the default package that `programs.neovim` selects, set `programs.neovim.package = pkgs.neovim-unwrapped` explicitly. If that still does not pick it up, switch to the explicit-package approach.

**Do not set `inputs.nixpkgs.follows` for the overlay.**
The overlay's CI builds and caches against its own pinned nixpkgs. Following ours would change the derivation hashes and cause cache misses and a long source build. The cost is a second nixpkgs copy in the lock file.

**Trust the nix-community cache in `modules/nixos/common.nix`.**
Add `nix.settings.extra-substituters = [ "https://nix-community.cachix.org" ]` and `extra-trusted-public-keys` with the matching key. The key must be checked against nix-community's documentation at apply time. This applies to every NixOS host automatically. Standalone home-manager machines run whatever Nix the user installed; they need `--accept-flake-config` or the same two lines in their own `nix.conf`. This stays a documented manual step, since this repo does not manage non-NixOS system Nix config.

## Risks / Trade-offs

- [Nightly breaks lazy.nvim, mason or tree-sitter in the dotfiles config] → Roll back by reverting the `flake.lock` entry for `neovim-nightly-overlay` (or `nix flake lock --override-input` to an earlier rev).
- [Cache miss means compiling Neovim from source] → The cache is configured on NixOS; watch the first build's output for substitution. On standalone machines the manual cache step above applies.
- [`tree-sitter` CLI from nixpkgs differs from the one nightly expects] → Not expected to matter; revisit only if parser builds fail.
- [Overlay is a third-party flake that could stop being maintained] → The revert path below is cheap.

## Migration Plan

Apply: add the input, wire the overlay in `lib/mkHome.nix` and `lib/mkNixos.nix`, add the cache settings, then `nix flake lock`.

Revert when 0.13 reaches nixos-unstable (check `nix eval nixpkgs#neovim-unwrapped.version`):
1. Remove the `neovim-nightly-overlay` input from `flake.nix`.
2. Remove the overlay from `lib/mkHome.nix` and `lib/mkNixos.nix`.
3. Remove the cache settings from `modules/nixos/common.nix`.
4. Run `nix flake lock` to drop the stale lock entries.
5. Archive a follow-up change that removes the "nightly" requirements from `editor-environment`.
