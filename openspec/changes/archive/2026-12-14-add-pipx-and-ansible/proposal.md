# Proposal

## Why

The `ttun` client is published on PyPI and is not packaged in nixpkgs. `pipx` gives it an isolated, upgradable install outside the Nix closure, installed by the user with `pipx install ttun`. Tom also wants Ansible among the developer tools.

## What Changes

- Add `pipx` and `ansible` (nixpkgs' `ansible-core`) to the CLI packages in `modules/home/dev-tools.nix`, so both are on `PATH` wherever the shared home profile is activated.
- Add two requirements to the `developer-environment` capability stating that these commands are provisioned.
- **BREAKING**: none.

## Capabilities

### New Capabilities
(none)

### Modified Capabilities
- `developer-environment`: adds requirements that the `pipx` command and the Ansible command-line tools are provisioned by the shared home profile.

## Impact

- **Affected code**: `modules/home/dev-tools.nix`.
- **Not affected**: `lib/unfree-allowlist.nix` (ansible-core is GPL-3.0-or-later, pipx is MIT; both free), `modules/nixos/common.nix`, `flake.nix`, `hosts/*`, and the uv configuration.
- **Assumptions**:
  - Tom installs ttun himself with `pipx install ttun`; the profile does not install it, pin its version or manage any ttun configuration.
  - `ansible` means nixpkgs' `ansible` attribute, which is `ansible-core` (`ansible`, `ansible-playbook`, `ansible-galaxy`, ...). Extra collections are fetched by the user with `ansible-galaxy`.
  - pipx puts apps in `~/.local/bin`. Nothing in this repo manages `PATH` (bash is owned by the dotfiles repo), so having `~/.local/bin` on `PATH` is the dotfiles repo's concern.
  - pipx defaults to the Nix `python3`, which ignores nix-ld. Wheels that need `libstdc++` (possibly ttun's `aiohttp[speedups]` extras) may fail to load; `pipx install --python <uv-managed python> ttun` or `--fetch-python` avoids that at install time.

## Non-goals

- Packaging ttun in Nix, or installing it from an activation step.
- Configuring ttun, `ansible.cfg`, inventories or credentials.
- Changing uv's or pipx's defaults or environment variables.
