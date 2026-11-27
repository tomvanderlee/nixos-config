# Design

## Context

See proposal.md - Why. The archived design (`2026-11-26-fix-bluetooth-reconnect-after-resume`, Decision 1) chose a oneshot service wanted by `post-resume.target`, on the assumption that NixOS reaches that target after every resume. That assumption was never verified; the target no longer exists on this release. The current nixpkgs recipe, which `nixos/modules/config/power-management.nix` itself uses for `sleep-actions`, is a unit tied to `sleep.target` whose stop action runs at resume.

## Goals / Non-Goals

**Goals:**
- `bluetooth.service` is restarted after every resume from suspend, on this and later NixOS releases.
- Verification proves the unit ran on a real resume.

**Non-Goals:**
- See proposal.md Non-goals.

## Decisions

1. **`sleep.target` with `ExecStop`.** Unit shape: `wantedBy = [ "sleep.target" ]; before = [ "sleep.target" ]; unitConfig.StopWhenUnneeded = true; serviceConfig = { Type = "oneshot"; RemainAfterExit = true; ExecStart = "${pkgs.coreutils}/bin/true"; ExecStop = "${pkgs.systemd}/bin/systemctl try-restart bluetooth.service"; }`. `systemd.special(7)` documents this: the unit is started before sleep, is stopped once `sleep.target` is no longer needed (after resume), and its stop commands then run. Alternatives: a `systemd-sleep(8)` hook script under `/etc/systemd/system-sleep` (works, but is unit-less, harder to inspect and not how this repo or nixpkgs does it); `powerManagement.resumeCommands` (it is also executed via `sleep-actions`' `preStop`, but is inline shell with no unit of our own and must not be mixed with the system's own actions); keeping the old target (does not exist).
2. **`before = [ "sleep.target" ]`, `wantedBy = [ "sleep.target" ]`, `RemainAfterExit`.** Needed so the unit is "active" during sleep and has something to stop when sleep ends. Without `RemainAfterExit` a oneshot would be inactive immediately and its `ExecStop` would never run.
3. **Keep `try-restart`.** It leaves a stopped daemon alone, as in the earlier spec scenario "Bluetooth is restarted only when it was running".
4. **Express the oneshot as `script`-less `ExecStart`/`ExecStop`.** `script`/`preStop` generate wrapper scripts; direct `ExecStop` lines keep the unit file readable and match the `systemd.special(7)` recipe.
5. **Keep the unit name and gating.** The `lib.mkIf config.hardware.bluetooth.enable` gate and the `desktop.enable` scope are unchanged, so the existing spec scenarios still hold with no spec delta.
6. **Verification checks behaviour, not linkage.** The earlier change verified only a symlink. This one confirms (a) `sleep.target` exists on the built system and the unit is linked under `sleep.target.wants`; (b) after a real suspend and resume, `journalctl -u bluetooth-resume-restart` shows the stop action running and `journalctl -u bluetooth` shows a stop/start pair right after the resume timestamp.

## Risks / Trade-offs

- [`ExecStop` may run before the controller is ready after resume] → bluetoothd's own log shows the controller resume event at the same moment; if the restart is too early, add `ExecStopPost`-style delay or ordering instead of abandoning the approach.
- [The unit is started on every sleep, including hibernate] → Acceptable; the restart after hibernate resume is also harmless.
- [Restart briefly drops connected devices after each resume] → Accepted in the earlier change.
- [The mouse may still fail to reconnect even when the unit runs] → The user's manual restart test says it should work; if not, the earlier hypothesis is wrong and the unit should be removed.

## Migration Plan

Apply with `nixos-rebuild switch`. Rollback: revert the commit and switch again. Nothing is persisted.
