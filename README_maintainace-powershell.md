# Maintenance PowerShell — architecture charter

This standalone library provides small, reusable PowerShell fragments for
initial creation and ongoing maintenance. Compose compatible typed inputs and
outputs; keep project-specific workflows in their consuming repositories.
The [distribution contract](.agent/policies/architecture.md#distribution-contract)
defines how these fragments are to be delivered as terminal commands.

## Layout

- Root: Composer, test runner, task scripts and agent rules.
- `library/`: domain fragments, internal function modules, templates and tests.
- `.agent/`: architecture, contract, safety and extension policies.
- Canonical capabilities include PowerShell modules, certificates and concat;
  the earlier certificate and concat paths are thin compatibility entry points.

## Add a feature area

Read [AGENTS.md](AGENTS.md), [architecture policy](.agent/policies/architecture.md)
and the [add-feature-area skill](.agent/skills/add-feature-area/SKILL.md).
Identify the existing owner, define the smallest useful operations and their
contracts, then add isolated fragments under `library/<area>/`. Reuse existing
helpers, preserve public entry points and make mutation explicit. Add templates
only when required, feature guides under `documentation/`, isolated Pester
tests and an example composition. Keep modules as loaders for independently
owned functions and avoid implicit global state.

## Verify

`pnpm run setup` explicitly ensures the pinned test module.
`pnpm test` invokes the same Pester runner as `./Test-Library.ps1`.
`pnpm test:integration` includes the opt-in local .NET integration tests.
Neither command installs tools, runs cloud mutations or changes tenant state.
