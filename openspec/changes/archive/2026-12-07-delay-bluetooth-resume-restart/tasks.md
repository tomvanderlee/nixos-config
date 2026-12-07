# Tasks

## 1. NixOS module

- [x] 1.1 In `modules/nixos/desktop.nix`, change the `ExecStop` of `bluetooth-resume-restart` to `-${pkgs.systemd}/bin/systemd-run --no-block --collect --on-active=8s --unit=bluetooth-resume-restart-delayed ${pkgs.systemd}/bin/systemctl try-restart bluetooth.service`; keep the `sleep.target` wiring, gate and unit name; update the comment above it to explain the 8-second delay and that the race with the kernel's resume work is a hypothesis; verify `nix eval '.#nixosConfigurations.toms-thinkpad.config.systemd.services.bluetooth-resume-restart.serviceConfig.ExecStop'` shows the new command
- [x] 1.2 Run `nix fmt -- modules/nixos/desktop.nix`, `nix flake check --no-build` and `nix build '.#nixosConfigurations.toms-thinkpad.config.system.build.toplevel' --no-link --print-out-paths`; verify all succeed and the built `bluetooth-resume-restart.service` has the new `ExecStop` line, `StopWhenUnneeded=true` and `RemainAfterExit=true`

## 2. Verification on the host

- [ ] 2.1 After `nixos-rebuild switch`, do a long suspend (overnight) where the mouse would otherwise fail; verify `journalctl -u bluetooth-resume-restart -u bluetooth-resume-restart-delayed -u bluetooth --since "-15min"` shows the unit stopping at resume and a `Stopping Bluetooth service...` / `Started Bluetooth service.` pair about 8 seconds after `PM: suspend exit`, and the mouse connects when clicked without a manual restart (done by the user; a short suspend does not count)

## Workflow follow-up

- If 2.1 fails with the delayed restart confirmed in the journal, the race hypothesis is wrong: capture `sudo btmon` during a failed reconnect (look for `le-connection-abort-by-local`) rather than changing the delay again.
