# Tasks

## 1. Update flake inputs

- [x] 1.1 Run `nix flake update nixpkgs home-manager`; verify with `git diff --stat flake.lock` that only the `nixpkgs` and `home-manager` nodes changed and `neovim-nightly-overlay`, `neovim-src`, `flake-parts` and `nixpkgs_2` are unchanged

## 2. Bump Claude Desktop

- [x] 2.1 In `pkgs/claude-desktop.nix`, set `version = "19.9903.1"` and replace both hashes with the SRI form of the apt index SHA256 for 19.9903.1 (amd64 `8b615bee7356063648abccaf8e8213bfd0bea095f57fb25415d0ab207a333ae3`, arm64 `7bf6ae490c122f41d1ee5a7af7d4c035e87c44eebe346baab8e19bc2153194c0`); verify by re-reading the index and by `nix build '.#homeConfigurations."tom@linux".activationPackage'` succeeding

## 3. Verify

- [x] 3.1 Run `nix fmt -- --check pkgs/claude-desktop.nix`, `nix flake check`, and `openspec validate update-flake-inputs-and-claude-desktop`

## Workflow follow-up

- Apply, archive and commit only when requested; no home-manager or NixOS switch is part of this change.
- No delta spec exists, so there is nothing to sync before archiving.
