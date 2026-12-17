# 0007. Oracle XE 21 image instead of Oracle Free

- **Status:** accepted
- **Date:** 2026-12-16 (recorded; switched in commit 8e2872f)

## Context
The compose file used to run `gvenzl/oracle-free:slim` (Oracle 23ai Free, PDB
`FREEPDB1`). It was switched to `gvenzl/oracle-xe:21-slim` (PDB `XEPDB1`)
because the Free image is stripped down too far: it's missing tooling that's
actually needed, RMAN (backup/recovery) in particular.

## Decision
Use `gvenzl/oracle-xe:21-slim`. The `db sql` helper runs `sqlplus` inside the
container against `XEPDB1`, so the host needs no Oracle client.

## Consequences
- A data volume made by a different image won't open. After switching:
  `db down oracle && docker volume rm databases_oradata`.
- If a missing feature ever turns up in XE as well, check it with
  `docker compose exec oracle ls $ORACLE_HOME/bin` before blaming the setup.
- 23ai-only features (JSON relational duality, `BOOLEAN` in SQL, ...) aren't available.
