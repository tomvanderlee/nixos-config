# editor-environment Specification

## Purpose

Governs what the shared home-manager profile provisions for the default editor (Neovim): the package and wrapper itself, non-interference with the user's externally-managed dotfiles editor configuration, and the native build toolchain that natively-built plugins in that configuration need.

## Requirements

### Requirement: Neovim is provisioned as the default editor
The shared home-manager profile SHALL install Neovim, set it as the default `$EDITOR`/`$VISUAL`, and provide a `vim` alias pointing to it, identically wherever the profile is activated (standalone or via a NixOS host).

#### Scenario: Neovim available after activation
- **WHEN** the shared home profile is activated on any supported platform
- **THEN** the `nvim` binary is on `PATH`, `$EDITOR`/`$VISUAL` resolve to `nvim`, and `vim` invokes `nvim`

### Requirement: Home-manager does not manage Neovim's config directory
The shared home-manager profile SHALL NOT write its own generated content to the user's Neovim configuration directory (`$XDG_CONFIG_HOME/nvim`), so that a separately-managed, externally-owned configuration (such as a personal dotfiles repository symlinked into place by another mechanism) can occupy that path without conflict.

#### Scenario: Config directory left free for external ownership
- **WHEN** the shared home profile is activated, independent of whether an external configuration has been placed at `$XDG_CONFIG_HOME/nvim` yet
- **THEN** no file under `$XDG_CONFIG_HOME/nvim` is created, modified, or symlinked by the home-manager-managed profile itself

### Requirement: A native build toolchain is available for editor plugins
The shared home-manager profile SHALL provide a C compiler and the `tree-sitter` CLI on `PATH`, so that natively-built Neovim plugins configured by an externally-managed configuration can compile successfully, on every platform this flake targets.

#### Scenario: Compiler and tree-sitter CLI available after activation
- **WHEN** the shared home profile is activated on NixOS or Darwin
- **THEN** a working C compiler (`cc`) and the `tree-sitter` CLI are both resolvable on `PATH` without any additional manual installation step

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
