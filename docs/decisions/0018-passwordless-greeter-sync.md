# 0018. The greeter follows theme switches without a password

- **Status:** accepted
- **Date:** 2026-12-17

## Context
Noctalia's `greeter_sync.auto_sync` re-syncs the login greeter's look on
every palette change. It does that through the polkit action
`org.noctalia.greeter.sync-appearance`, which runs one fixed root helper
(`/usr/bin/noctalia-greeter-apply-appearance --sync`). The action defaults to
`auth_admin`, so every colorscheme switch (0016) asked for a password.

## Decision
`system/etc/polkit-1/rules.d/50-noctalia-greeter-sync.rules` returns YES for
that one action only, and only for wheel members in a local, active session.
`scripts/apply-system.sh` installs it as the `polkit` target, and only where
the helper exists. polkitd reloads rules by itself. `check.sh` syntax-checks
the rule with `node --check`, because polkit silently ignores a rule that
doesn't parse.

## Consequences
- A theme switch now updates the greeter too, silently.
- The risk is limited to what that helper does. It copies the user's Noctalia
  appearance into the greeter's directory. It can't run arbitrary commands,
  and remote (SSH) sessions are still asked.
- If Noctalia renames the action, the prompts come back. Check the id with
  `cat /usr/share/polkit-1/actions/org.noctalia.greeter.*`.
