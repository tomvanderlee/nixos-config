# Spec Delta

## ADDED Requirements

### Requirement: The pgvector extension is available
When enabled, the development PostgreSQL server SHALL have the `vector` extension (pgvector) installed, so that `CREATE EXTENSION vector` succeeds in any database on the server and dumps that use it can be restored.

#### Scenario: Extension is available on the server
- **WHEN** the service is running and `psql -h localhost -U postgres -c "select name from pg_available_extensions where name = 'vector'"` is run
- **THEN** one row with `vector` is returned

#### Scenario: Extension can be created in a user database
- **WHEN** a database is created on demand and `CREATE EXTENSION vector;` is run in it
- **THEN** it succeeds and a `vector(768)` column can be defined

### Requirement: Extensions are not created declaratively
The module SHALL NOT create any extension in any database. Enabling an extension per database is left to the user or to a restored dump.

#### Scenario: Fresh server has no extension enabled
- **WHEN** the service first starts on the dev host and `\dx` is run in the default `postgres` database
- **THEN** only the built-in `plpgsql` extension is listed
