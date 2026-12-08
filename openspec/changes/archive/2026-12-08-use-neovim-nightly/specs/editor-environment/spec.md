# Spec Delta

## ADDED Requirements

### Requirement: Neovim is provisioned from nightly builds
The shared home-manager profile SHALL provision Neovim from the upstream nightly build (the 0.13 development line) rather than the Neovim release packaged in nixpkgs, on every platform where the nightly build is available, whether the profile is activated standalone or through a NixOS host.

#### Scenario: Nightly Neovim after standalone activation
- **WHEN** the shared home profile is activated via `homeConfigurations."tom@linux"`
- **THEN** `nvim --version` reports a development build of the 0.13 line instead of the nixpkgs-packaged release

#### Scenario: Nightly Neovim after NixOS activation
- **WHEN** a NixOS host built from this flake is activated
- **THEN** the home-manager-provided `nvim` is the same nightly build as in the standalone profile

#### Scenario: Config directory ownership is unaffected
- **WHEN** the nightly Neovim is provisioned
- **THEN** no file under `$XDG_CONFIG_HOME/nvim` is created, modified, or symlinked by the home-manager-managed profile

### Requirement: Nightly builds are fetched from the binary cache on NixOS hosts
Every NixOS host built from this flake SHALL be configured to trust and use the nix-community binary cache, so that the nightly Neovim build is substituted rather than compiled locally.

#### Scenario: Cache configured on NixOS hosts
- **WHEN** the NixOS configuration of any host is evaluated
- **THEN** the nix-community binary cache and its public key are present in the host's Nix settings in addition to the default cache
