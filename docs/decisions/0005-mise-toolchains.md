# 0005. mise manages language toolchains; uv uses that Python

- **Status:** accepted
- **Date:** 2026-12-16 (recorded)

## Context
Node, Python, Rust, Java, Gradle and Maven are needed at specific versions,
the same on every machine, without fighting the Arch system packages.

## Decision
`mise/.config/mise/config.toml` pins exact versions globally, and
`install-base.sh` runs `mise install`. uv is set to `python-preference =
"only-system"` and `python-downloads = "never"`, so it uses the Python on PATH
(mise's) instead of downloading its own copies.

## Consequences
- One Python per machine to reason about. Upgrading means changing the version in
  mise's config and running `mise install`.
- A project needing a different Python adds its own `mise.toml`; uv follows.
- Java for jdtls (Neovim) also comes from mise, so jdtls needs a shell where
  mise is active (i.e. launch nvim from zsh).
