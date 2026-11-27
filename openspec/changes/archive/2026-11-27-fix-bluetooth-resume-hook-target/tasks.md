# Tasks

## 1. NixOS module

- [x] 1.1 In `modules/nixos/desktop.nix`, change `systemd.services.bluetooth-resume-restart` to the `sleep.target` pattern per design.md Decision 1 (`wantedBy`/`before` `sleep.target`, `StopWhenUnneeded`, `Type = "oneshot"`, `RemainAfterExit = true`, a no-op `ExecStart`, `ExecStop` = `systemctl try-restart bluetooth.service`), keeping the `hardware.bluetooth.enable` gate; update the comment to describe the new mechanism and why `post-resume.target` is not used; verify `nix eval '.#nixosConfigurations.toms-thinkpad.config.systemd.services.bluetooth-resume-restart.wantedBy'` returns `[ "sleep.target" ]`
- [x] 1.2 Run `nix fmt -- modules/nixos/desktop.nix`, `nix flake check --no-build` and `nix build '.#nixosConfigurations.toms-thinkpad.config.system.build.toplevel' --no-link --print-out-paths`; verify all succeed, the output contains `etc/systemd/system/sleep.target.wants/bluetooth-resume-restart.service`, and its unit file has `StopWhenUnneeded=yes`, `RemainAfterExit=yes` and the `ExecStop` line

## 2. Verification on the host

- [x] 2.1 After `nixos-rebuild switch`, verify `systemctl status bluetooth-resume-restart` shows it loaded and enabled; it stays inactive (dead) outside a suspend because `sleep.target` is only active while sleeping, and it is also inactive again after resume, so the journal in 2.2 is the only evidence that it ran (done by the user)
- [x] 2.2 Suspend and resume once, then verify the unit ran: `journalctl -u bluetooth-resume-restart --since "-10min"` shows the stop action running, and `journalctl -u bluetooth --since "-10min"` shows `Stopping Bluetooth service...` / `Started Bluetooth service.` within seconds of the resume (`PM: suspend exit`), and the mouse reconnects when clicked (done by the user)
