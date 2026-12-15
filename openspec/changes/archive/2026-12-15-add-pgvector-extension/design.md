# Design

## Context

`modules/nixos/dev-postgresql.nix` configures `services.postgresql` with `postgresql_18` and deliberately no `ensureDatabases`/`ensureUsers` (see the archived `add-dev-postgresql` change). See proposal.md for motivation.

## Goals / Non-Goals

**Goals:** make `CREATE EXTENSION vector` work on the dev server with the smallest possible change.

**Non-Goals:** a general extension option, other extensions, matching production's exact pgvector version.

## Decisions

- **`services.postgresql.extensions = ps: [ ps.pgvector ];`** in the module, unconditionally (inside the existing `development.postgresql.enable` guard). NixOS then builds a `postgresql-and-plugins` package from `postgresql_18` and the listed extensions. Alternatives: a new option such as `development.postgresql.extensions` (more surface than one extension warrants; add it when a second extension is needed) or a per-host override in `hosts/toms-thinkpad` (the module is where the version pin lives, and other dev hosts would want the same).
- **Do not create the extension declaratively.** `CREATE EXTENSION` is per database, and the module has no databases. `initialScript` would only affect the `postgres` database at first initialisation, which is useless for restored databases and does nothing on an existing data directory. Dumps carry their own `CREATE EXTENSION`.
- **Keep the pre-made edit.** It is exactly this decision, already evaluated by the author. Apply only verifies it and commits it.
- **Version drift is accepted.** nixpkgs ships pgvector 0.8.7 against production's 0.8.1. Pinning an older release would mean maintaining an override for no functional gain in a dev database.

## Risks / Trade-offs

- [`postgresql.service` restarts on switch] → Brief, local, data directory untouched. Run the rebuild when no one is using the database.
- [`extensions` changes the server package path, so a stale `psql` client or `pg_dump` from `postgresql_18` is still fine] → The client tools in `environment.systemPackages` are the same major version, so nothing changes for them.
- [Newer pgvector than production] → Accepted, see the decision above.
