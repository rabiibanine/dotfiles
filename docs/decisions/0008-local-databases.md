# 0008. Local databases: one compose file, profiles, localhost-only

- **Status:** accepted
- **Date:** 2026-12-16 (recorded)

## Context
Postgres and Oracle are needed for development, but rarely both at once, and
Oracle is heavy.

## Decision
`databases/compose.yaml` defines both behind compose **profiles**, so nothing
starts unless named (`db up postgres`). Ports are bound to `127.0.0.1` only.
Passwords come from a gitignored `.env` (`:?` makes compose fail loudly if
one is missing). The `db` zsh function wraps it and prints each real command
so nothing is hidden.

## Consequences
- `.env` has to exist even for `db status`.
- `databases/init/<engine>/` scripts only run on the first start with an empty volume.
- These folders have to exist and be owned by the user. If Docker creates them,
  they end up root-owned (see agent-notes).
