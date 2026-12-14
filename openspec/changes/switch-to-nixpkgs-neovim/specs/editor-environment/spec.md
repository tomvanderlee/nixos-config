## ADDED Requirements

### Requirement: Neovim is provisioned from nixpkgs at version 0.13 or newer
The shared home-manager profile SHALL provision Neovim from the nixpkgs release package, at version 0.13 or newer, on every platform where the profile is activated, whether standalone or through a NixOS host. No nightly or third-party overlay SHALL be applied to Neovim.

#### Scenario: nixpkgs Neovim after standalone activation
- **WHEN** the shared home profile is activated via `homeConfigurations."tom@linux"`
- **THEN** `nvim --version` reports a 0.13 release (not a development build) and the `nvim` store path comes from nixpkgs

#### Scenario: nixpkgs Neovim after NixOS activation
- **WHEN** a NixOS host built from this flake is activated
- **THEN** the home-manager-provided `nvim` is the same nixpkgs build as in the standalone profile

#### Scenario: Config directory ownership is unaffected
- **WHEN** Neovim is provisioned from nixpkgs
- **THEN** no file under `$XDG_CONFIG_HOME/nvim` is created, modified, or symlinked by the home-manager-managed profile

## REMOVED Requirements

### Requirement: Neovim is provisioned from nightly builds
**Reason**: Temporary requirement. Neovim 0.13 is now in nixpkgs, so the nightly overlay is no longer needed.
**Migration**: Replaced by "Neovim is provisioned from nixpkgs at version 0.13 or newer"; remove the `neovim-nightly-overlay` input and overlay wiring.

### Requirement: Nightly builds are fetched from the binary cache on NixOS hosts
**Reason**: The nix-community binary cache was added only to substitute the nightly Neovim build.
**Migration**: Remove `extra-substituters` and `extra-trusted-public-keys` for `nix-community.cachix.org` from `modules/nixos/common.nix`; standalone machines no longer need `--accept-flake-config`.
