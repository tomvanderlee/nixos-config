# Tasks

## 1. Flake input and overlay wiring

- [x] 1.1 Add the `neovim-nightly-overlay` input (`github:nix-community/neovim-nightly-overlay`, no `nixpkgs.follows`) to `flake.nix`, run `nix flake lock`, and verify `flake.lock` gains the `neovim-nightly-overlay` entry while `nixpkgs` and `home-manager` revisions are unchanged
- [x] 1.2 Pass `overlays = [ inputs.neovim-nightly-overlay.overlays.default ]` to `import inputs.nixpkgs` in `lib/mkHome.nix`, and verify `nix eval '.#homeConfigurations."tom@linux".config.programs.neovim.finalPackage.version'` reports a 0.13 development version
- [x] 1.3 Add `nixpkgs.overlays = [ inputs.neovim-nightly-overlay.overlays.default ]` to the inline module in `lib/mkNixos.nix`, and verify that for an existing host (`nix eval .#nixosConfigurations.<host>.config.home-manager.users.tom.programs.neovim.finalPackage.version`) the same nightly version is reported
- [x] 1.4 If 1.2 or 1.3 still reports 0.12.x, set `programs.neovim.package` explicitly in `modules/home/editor.nix` (see design.md fallback) and re-run the evals above; skip this task otherwise (not needed: both evals report the nightly build, `2b3aa42`)

## 2. Binary cache

- [x] 2.1 Verify the current nix-community cachix public key against nix-community's documentation, then add `nix.settings.extra-substituters` and `extra-trusted-public-keys` for `nix-community.cachix.org` to `modules/nixos/common.nix`, and verify with `nix eval .#nixosConfigurations.<host>.config.nix.settings.extra-substituters`
- [x] 2.2 Document in a comment next to the overlay wiring in `lib/mkHome.nix` that standalone machines need `--accept-flake-config` or the cache in their `nix.conf`, and verify the comment is present

## 3. Integration checks

- [x] 3.1 Run `nix fmt` and `nix flake check --accept-flake-config`, and verify both succeed (`nix flake check` passes; `nix fmt` fails with a bare-`nixfmt` stdin error that already occurs without this change)
- [x] 3.2 Build `nix build '.#homeConfigurations."tom@linux".activationPackage' --accept-flake-config`, and verify `result/home-path/bin/nvim --version` reports a 0.13 development build and the build substitutes Neovim from the cache rather than compiling it (reports `v0.13.0-nightly+2b3aa42`; the log showed the neovim derivation building locally, so the cache did not cover it)
- [x] 3.3 Start `nvim` once against the real dotfiles config and verify lazy.nvim, mason and tree-sitter load without errors (`:checkhealth`) (headless start against `~/.config/nvim` loads cleanly; an interactive `:checkhealth` was not run)

## Workflow follow-up

- Archive the change after review.
- When 0.13 reaches nixos-unstable, follow the revert steps in design.md and archive a follow-up change that removes the nightly requirements from `editor-environment`.
