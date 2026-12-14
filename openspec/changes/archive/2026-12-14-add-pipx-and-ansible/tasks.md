# Tasks

## 1. Provision pipx and Ansible

- [x] 1.1 Add `pipx` and `ansible` to the `home.packages` list in `modules/home/dev-tools.nix`; verify with `nix fmt -- --check modules/home/dev-tools.nix`, `nix flake check`, and `nix eval '.#homeConfigurations."tom@linux".config.home.packages' --apply 'ps: map (p: p.pname or "") ps'` listing `pipx` and `ansible-core`
- [x] 1.2 Verify `openspec validate add-pipx-and-ansible` passes

## Workflow follow-up

- Apply, sync and archive only when requested; no home-manager switch is part of this change.
- After switching, the user runs `pipx install ttun` (adding `--python` or `--fetch-python` if native wheels fail to load).
