# Tasks

## 1. Gate

- [ ] 1.1 Verify `nixos-unstable` ships Neovim 0.13: `nix eval --raw github:nixos/nixpkgs/nixos-unstable#neovim-unwrapped.version` prints `0.13.x` or newer. If it prints 0.12.x, stop and do not apply the remaining tasks

## 2. Remove the nightly overlay

- [ ] 2.1 In `flake.nix`, remove the `neovim-nightly-overlay` input and its comment; in `lib/mkHome.nix` remove the `overlays` entry and comment; in `lib/mkNixos.nix` remove the `nixpkgs.overlays` line and comment; verify `grep -rn "neovim-nightly" flake.nix lib modules` finds nothing
- [ ] 2.2 In `modules/nixos/common.nix`, remove the nix-community `extra-substituters` and `extra-trusted-public-keys` settings and their comment; verify `grep -rn "nix-community.cachix" modules lib flake.nix` finds nothing
- [ ] 2.3 Run `nix flake update nixpkgs` and `nix flake lock`; verify `flake.lock` no longer has `neovim-nightly-overlay`, `neovim-src`, `flake-parts` or `nixpkgs_2` nodes and that `nix eval --raw '.#homeConfigurations."tom@linux".pkgs.neovim-unwrapped.version'` prints 0.13.x

## 3. Verify

- [ ] 3.1 Run `nix fmt -- --check flake.nix lib/mkHome.nix lib/mkNixos.nix modules/nixos/common.nix`, `nix flake check`, `nix build '.#homeConfigurations."tom@linux".activationPackage'`, and `openspec validate switch-to-nixpkgs-neovim`

## Workflow follow-up

- Apply, sync, archive and commit only when requested and only after the gate passes; no home-manager or NixOS switch is part of this change.
