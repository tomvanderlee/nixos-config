{ inputs }:
{ username, system, extraModules ? [ ] }:
let
  unfreeAllowlist = import ./unfree-allowlist.nix;
in
inputs.home-manager.lib.homeManagerConfiguration {
  pkgs = import inputs.nixpkgs {
    inherit system;
    # Nightly Neovim (temporary, until 0.13 is in nixpkgs). Standalone
    # machines need `--accept-flake-config` (or the nix-community cache in
    # their nix.conf) to substitute it instead of compiling from source.
    overlays = [ inputs.neovim-nightly-overlay.overlays.default ];
    config.allowUnfreePredicate = pkg:
      builtins.elem (inputs.nixpkgs.lib.getName pkg) unfreeAllowlist;
  };
  modules = [ ../users/${username}.nix ] ++ extraModules;
}
