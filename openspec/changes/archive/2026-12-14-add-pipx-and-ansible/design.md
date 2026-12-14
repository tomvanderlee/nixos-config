# Design

## Context

`modules/home/dev-tools.nix` holds the client CLI tools in one `home.packages` list. Nixpkgs has no `ttun` package; the client is on PyPI. See proposal.md for motivation.

## Goals / Non-Goals

**Goals:**
- `pipx` and Ansible are on `PATH` after activation.

**Non-Goals:**
- Making the ttun install declarative or reproducible.
- Making `~/.local/bin` part of `PATH` (owned by the dotfiles repo).

## Decisions

- **Provision `pipx` and let the user run `pipx install ttun`.** The profile stays free of mutable, network-dependent state, and ttun upgrades with `pipx upgrade` rather than a flake change.
  - *Alternative: package ttun in Nix* (`buildPythonApplication` + `fetchPypi`). Rejected: every release needs a hash bump, and ttun's `websockets~=16.0` / `aiohttp~=3.13.5` pins would likely need relaxing against nixpkgs' versions.
  - *Alternative: `uv tool install ttun` from `home.activation`.* Rejected: impure, needs network at activation, and the uv config here is deliberately file-based rather than activation-driven.
  - *Alternative: use `uv tool` directly (uv is already installed).* The user chose pipx.
- **`pkgs.ansible` rather than a collections bundle.** It is `ansible-core`, which is enough for `ansible` and `ansible-playbook`; collections come from `ansible-galaxy` when needed.
- **Both go in `dev-tools.nix`**, next to the other client CLIs, rather than `cli-tools.nix`, which holds general shell utilities.

## Risks / Trade-offs

- [pipx defaults to the Nix `python3`, which ignores nix-ld, so native wheels needing `libstdc++` can fail to load] → Install with `pipx install --python <uv-managed python> ttun` or `--fetch-python`. No environment variable is set by the profile because nothing sources home-manager's session variables here.
- [`~/.local/bin` may not be on `PATH`, so `ttun` would not be found] → Owned by the dotfiles repo; `pipx ensurepath` is the manual fallback.
