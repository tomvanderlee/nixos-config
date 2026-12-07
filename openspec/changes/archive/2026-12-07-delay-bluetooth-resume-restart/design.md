# Design

## Context

See proposal.md - Why. The unit is a `sleep.target` oneshot with `RemainAfterExit` and `StopWhenUnneeded`, whose `ExecStop` runs at resume. `ExecStop` currently calls `systemctl try-restart bluetooth.service` directly, i.e. in the same second as `PM: suspend exit`.

## Goals / Non-Goals

**Goals:**
- Restart `bluetooth.service` a few seconds after resume, without delaying or blocking the resume itself.
- No stacked or failing restarts when resumes happen close together.

**Non-Goals:**
- See proposal.md Non-goals.

## Decisions

1. **Delay with a transient `systemd-run` timer, not `sleep` in `ExecStop`.** A `sleep 8` in `ExecStop` would hold the unit in `deactivating` for 8 seconds and keep `sleep.target`'s teardown waiting on it. `systemd-run --no-block --on-active=8s` returns at once and lets PID 1 run the restart later. Tested on this host (user manager): the timer is created, the service runs, and a second call with the same `--unit` name is refused with `Unit ...timer was already loaded or has a fragment file`.
2. **Fixed transient unit name `bluetooth-resume-restart-delayed`.** A second resume while the first timer is still pending does not queue a second restart; the first timer still fires. The refused duplicate returns non-zero, so the command is prefixed with `-` in `ExecStop` and does not mark the unit failed.
3. **`--collect`.** Garbage-collects the transient service and timer after they run, so the name is free for the next resume.
4. **`--on-active` (monotonic clock).** The timer counts awake time, not suspended time. If the machine suspends again within the 8 seconds, the timer is still pending when it resumes, the next resume's `systemd-run` is refused as a duplicate, and the pending timer fires after its remaining awake time. That gives one restart per cluster of quick suspend/resume cycles, which is acceptable.
5. **8 seconds.** The user's choice. It is a guess at a window after the kernel's resume work and before the user clicks the mouse. It is not measured; tuning it later is a one-line change.
6. **Keep everything else.** Unit name, `sleep.target` wiring, `hardware.bluetooth.enable` gate and `try-restart` stay as in the archived change, so no spec delta is needed.

Alternatives considered: `sleep` in `ExecStop` (blocks teardown, see 1); a separate path/timer unit watching for the resume event (more units for the same effect); a `systemd-sleep` hook script (no unit, harder to inspect); restarting later only after a failed click (would need detecting the failure, out of scope).

## Risks / Trade-offs

- [The race hypothesis is wrong and the delay changes nothing] → The verification and fallback in proposal.md decide this; the next step is a `btmon` capture, not a different delay.
- [A device used within the 8-second window is dropped by the restart] → Accepted; same drop as before, just later.
- [`systemd-run` from `ExecStop` might not behave like a shell run] → The unit file is built and checked in the build step; the only real test is a resume, which the host-verification tasks cover.
- [Timer left pending if the machine is powered off within 8 seconds] → Transient units do not survive a reboot, so nothing persists.

## Migration Plan

Apply with `nixos-rebuild switch`. Rollback: revert the commit and switch again; transient units leave nothing behind.
