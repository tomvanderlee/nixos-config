# Tasks

## 1. Enable pgvector in the dev PostgreSQL module

- [x] 1.1 Confirm `modules/nixos/dev-postgresql.nix` contains `extensions = ps: [ ps.pgvector ];` after `package = pkgs.postgresql_18;` (already present, uncommitted) and verify `nix eval --raw '.#nixosConfigurations.toms-thinkpad.config.services.postgresql.finalPackage.name'` reports `postgresql-and-plugins-18.*`
- [x] 1.2 Verify `nix build --dry-run '.#nixosConfigurations.toms-thinkpad.config.system.build.toplevel'` succeeds and the only new download is pgvector
- [ ] 1.3 After the user runs `nixos-rebuild switch`, verify `psql -h localhost -U postgres -c "select name, default_version from pg_available_extensions where name = 'vector'"` returns a row, and that `createdb`, `CREATE EXTENSION vector;` and a `vector(768)` column work in a scratch database, then drop it

## Workflow follow-up

- Sync the delta spec to `dev-postgresql`, archive the change, and commit the module edit together with the archived change.
