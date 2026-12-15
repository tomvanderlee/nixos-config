# Proposal

## Why

The local development PostgreSQL (`development.postgresql.enable`, PostgreSQL 18 on `toms-thinkpad`) has no `vector` extension in `pg_available_extensions`. A copy of the production database, which uses pgvector (`vector(768)` columns), cannot be restored locally: the dump contains `CREATE EXTENSION vector` and fails without the extension's files on the server.

## What Changes

- The dev PostgreSQL module installs pgvector into the server via `services.postgresql.extensions = ps: [ ps.pgvector ];`, making the `vector` extension available in every database on the server.
- The module does not run `CREATE EXTENSION`. Extensions are enabled per database, which the user (or a restored dump) does. This keeps the existing no-`ensureDatabases` stance: the module creates no databases, so there is nowhere for it to enable the extension.
- The edit is already in the working tree, uncommitted: one line after `package = pkgs.postgresql_18;` in `modules/nixos/dev-postgresql.nix`. It evaluates, and `nix build --dry-run` on `toms-thinkpad` shows only `pgvector-0.8.7` (about 264 KiB) as a new download plus rebuilt systemd units. The apply step verifies and commits it rather than rewriting it.
- On `nixos-rebuild switch`, `postgresql.service` restarts. The data directory is untouched.

## Capabilities

### New Capabilities

None.

### Modified Capabilities

- `dev-postgresql`: adds a requirement that the `vector` extension is installed and available on the dev server, and that the module does not create it in any database.

## Impact

- `modules/nixos/dev-postgresql.nix`: the one-line `extensions` setting.
- `openspec/specs/dev-postgresql/spec.md`: the delta is synced on archive.
- Hosts that do not enable `development.postgresql.enable` are unaffected.
- The packaged pgvector (0.8.7) is newer than the production one (0.8.1). A dump restores fine, since `CREATE EXTENSION vector` installs the version the server provides. Anyone comparing query results or index behaviour between the two should keep that difference in mind.
- Non-goals: other extensions, `ensureDatabases`/`ensureUsers`, changing the PostgreSQL major version, and pinning pgvector to 0.8.1.
