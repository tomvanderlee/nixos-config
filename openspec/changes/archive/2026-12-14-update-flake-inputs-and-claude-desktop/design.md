# Design

## Context

`flake.lock` pins `nixpkgs` (nixos-unstable) and `home-manager`; `neovim-nightly-overlay` carries its own `nixpkgs` on purpose so the nix-community cache keeps hitting. `pkgs/claude-desktop.nix` repackages Anthropic's `.deb`; its header comment documents the bump procedure (apt `Packages` index per architecture). See proposal.md for scope.

## Goals / Non-Goals

**Goals:**
- Fresh `nixpkgs` and `home-manager` locks, and the newest Claude Desktop pin, with the profile still evaluating and building.

**Non-Goals:**
- Touching the Neovim nightly wiring.

## Decisions

- **`nix flake update nixpkgs home-manager` rather than a bare `nix flake update`.** A bare update would also move `neovim-nightly-overlay`, and the user wants Neovim handled separately.
- **Convert the apt index's hex SHA256 to SRI** (`nix hash convert --hash-algo sha256 --to sri <hex>`) for both `x86_64-linux` (amd64) and `aarch64-linux` (arm64), as in the previous bump (c5071c9).
- **Pin the last entry of the apt index (19.9903.1)**; the index is appended chronologically, not sorted numerically.

## Risks / Trade-offs

- [Newer nixpkgs breaks evaluation or a package] → `nix flake check` and `nix build '.#homeConfigurations."tom@linux".activationPackage'` before committing; revert `flake.lock` if needed.
- [Claude Desktop 19.x needs libraries the derivation does not list] → the build fails in `autoPatchelfHook`; add the missing library to `buildInputs`, or keep the old pin.
- [Does not build/run the aarch64 package here] → only its hash is checked, from the index.
