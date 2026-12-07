# Proposal

## Why

The `bluetooth-resume-restart` unit now runs on every resume (fixed by `2026-11-27-fix-bluetooth-resume-hook-target`), but on 2026-12-04, after a 16-hour suspend, it did not fix the MX Master. The journal for that resume shows:

- 09:14:52: the machine resumed; in the same second the unit stopped and `bluetooth.service` was stopped and started again. The old `bluetoothd` was still logging `Controller resume with wake event 0x0` while it terminated, so the kernel's own Bluetooth resume handling was still running.
- 09:16:01: the Keychron reconnected on its own; the MX Master never did.
- 09:18:43: a manual `systemctl restart bluetooth`, about 4 minutes after resume. The mouse connected at 09:18:46.

A restart in the same second as resume did not help; a restart minutes later did. The working hypothesis is a race: the new daemon re-arms reconnection for bonded LE devices while the kernel is still finishing its resume work, and that work undoes or overrides it. **This is unproven.** The timing fits, but the journal cannot show what happens inside the kernel's resume step.

The earlier apparent success on 2026-11-27 was a 10-second suspend, where the mouse most likely never disconnected, so it showed only that the unit runs, not that it fixes anything.

## What Changes

- In `modules/nixos/desktop.nix`, make the `bluetooth-resume-restart` unit's `ExecStop` schedule the restart 8 seconds after resume instead of running it immediately: `systemd-run --no-block --collect --on-active=8s --unit=bluetooth-resume-restart-delayed systemctl try-restart bluetooth.service`, with the command prefixed by `-` so a refused duplicate is not a failure.
- Keep the `sleep.target` hookup, the `hardware.bluetooth.enable` gate, the unit name and the no-op `ExecStart`; update the stopgap comment to describe the delay and its reason.
- **BREAKING**: none.

## Capabilities

### New Capabilities
(none)

### Modified Capabilities
(none)

The `gnome-desktop` requirement "Bluetooth devices recover after resume from suspend" already says the daemon is restarted after each resume and the mouse reconnects; it does not state a timing, so it is unchanged. The change sets `skip_specs: true`.

## Impact

- **Affected code**: `modules/nixos/desktop.nix`.
- **Not affected**: `openspec/specs/*`, `modules/home/*`, `modules/nixos/common.nix`, `flake.nix`, `hosts/*`, headless hosts.
- **Side effects**: the restart (and the brief drop of connected devices) now happens 8 seconds after resume instead of at once. A device the user clicks within those 8 seconds can connect and then be dropped by the restart.
- **Assumptions** (recorded, not needing clarification):
  - 8 seconds is the user's chosen value. It is a guess at "after the kernel's resume work, before the user clicks"; it is not measured.
  - The restart still has to be unconditional; detecting a failed reconnect is out of scope.

## Non-goals

- Any Bluetooth settings (`FastConnectable`, `Privacy`, `ControllerMode`).
- librepods and fingerprint (fprintd) behaviour.
- Fixing the underlying BlueZ/kernel bug.
- Measuring how long the kernel's resume work takes.

## Verification and fallback

A short suspend proves nothing. Success means: after a long suspend (overnight) where the mouse would otherwise fail, the journal shows the unit stopping at resume, a `Stopping Bluetooth service...` / `Started Bluetooth service.` pair about 8 seconds after `PM: suspend exit`, and the mouse connects when clicked. If it still fails, the race theory is wrong; the next step is a `btmon` capture of a failed reconnect (look for `le-connection-abort-by-local`, as in bluez/bluez#871) instead of another timing change.
