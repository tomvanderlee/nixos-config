# Proposal

## Why

The `bluetooth-resume-restart` unit added by the archived change `2026-11-26-fix-bluetooth-reconnect-after-resume` never runs. It is wanted by and ordered after `post-resume.target`, which NixOS 26.05 removed (nixpkgs release notes, `rl-2605.section.md`: "`post-resume.target` has been removed. See `systemd.special(7)` about `sleep.target` for instructions on ordering a process after resume with `ExecStop=`."). Nothing ever starts the target, so the unit only sits linked under `post-resume.target.wants`.

Observed on toms-thinkpad (NixOS 26.11) after the change was switched in:
- `systemctl cat post-resume.target` and `post-resume.service` report "No files found".
- `journalctl -u bluetooth-resume-restart.service` has no entries since the switch.
- After the resumes on 2026-11-26 08:30 and 2026-11-27 09:03, `bluetooth.service` was restarted only about 7 minutes later each time, which matches manual restarts, not the unit.

The earlier change's verification checked only that the unit was linked into `post-resume.target.wants`, not that the target exists or that the unit runs. The Bluetooth workaround therefore has not worked yet.

## What Changes

- In `modules/nixos/desktop.nix`, replace the `post-resume.target` hookup of `bluetooth-resume-restart` with the `sleep.target` pattern from `systemd.special(7)`, as nixpkgs' own `sleep-actions` unit does: a `oneshot` unit with `RemainAfterExit = true` and `StopWhenUnneeded = true`, `wantedBy` and `before` set to `sleep.target`, whose `ExecStop` runs `systemctl try-restart bluetooth.service`. systemd stops the unit when `sleep.target` is no longer needed, which happens at resume, so `ExecStop` runs after resume.
- Keep the unit name, the `hardware.bluetooth.enable` gate inside the `desktop.enable` block, and the stopgap comment (updated to describe the new mechanism).
- **BREAKING**: none.

## Capabilities

### New Capabilities
(none)

### Modified Capabilities
(none)

The requirement "Bluetooth devices recover after resume from suspend" in `gnome-desktop` is already correct and is not changed; only the implementation was broken. The change sets `skip_specs: true`.

## Impact

- **Affected code**: `modules/nixos/desktop.nix`.
- **Not affected**: `openspec/specs/*` (no requirement changes), `modules/home/*`, `modules/nixos/common.nix`, `flake.nix`, `hosts/*`, headless hosts.
- **Side effect** (unchanged from the earlier change): the restart briefly drops connected Bluetooth devices after each resume.
- **Assumptions** (recorded, no clarification needed):
  - The user's confirmed manual workaround (`systemctl restart bluetooth` fixes the mouse after a failed resume) still stands; this change only makes the restart automatic.
  - `ExecStop` of a `StopWhenUnneeded` unit tied to `sleep.target` runs after the machine has resumed and before userspace is fully back, which is the documented use. If the restart turns out to run too early for the controller, add a short delay or `After=` ordering rather than reverting.

## Non-goals

- Any Bluetooth settings (`FastConnectable`, `Privacy`, `ControllerMode`), per the earlier change.
- librepods, fingerprint (fprintd) or other resume problems.
- Editing the archived change's artifacts; its Decision 1 stays as history and this change records the correction.
- Detecting whether the mouse failed to reconnect; the restart stays unconditional.
