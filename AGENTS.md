# Maintenance PowerShell — agent instructions

## Purpose

Build reusable PowerShell operations for **initial creation and ongoing
maintenance**. Apply the single-responsibility principle: each fragment does
one meaningful job and can be tested independently. Design its inputs and
outputs so callers can compose it with other fragments instead of copying its
logic. Keep project-specific workflows in their consuming projects.

The library must ultimately expose supported operations as commands in the
user's PowerShell terminal. Preserve existing script entry points as that
interface is introduced. Verify the [distribution contract](.agent/policies/architecture.md#distribution-contract)
before documenting terminal availability as delivered.

Read `README_maintainace-powershell.md` for the architectural
intention and future extension directions. Inspect the actual working tree and
applicable nested instructions before changing anything. This repository does
not automatically implement every proposed capability in its README.

## Workspace layout

The standalone Git repository owns root entry points (`Composer.ps1`,
`Test-Library.ps1`, `Setup-Library.ps1` and `concat.ps1`), agent policies and package task scripts.
Reusable domains, internal fragments, templates and Pester suites live under
`library/`. Root entry points resolve implementation paths relative to
`$PSScriptRoot/library`; domain fragments resolve siblings relative to their
own script directory. Canonical certificates live under `library/certificates/`; the root certificate path and `scripts/concat.ps1` are compatibility entry points.

## Non-negotiable working rules

Reserve `library/azure/entra-id/` for major user-facing Entra operations, such
as creating, modifying or deleting an app registration. Do not expose individual
helper steps or example validators there.
Expose template-driven Entra workflows only there, not through separate feature
entry points in the fragment or template trees.
Use `library/internal/Fragments/Azure/entra-id/` only for small reusable Entra
functions, and `library/internal/Fragments/Azure/graphApi/` for reusable Graph API functions.
Keep Bicep templates in `library/templates/bicep/`, not alongside PowerShell functions.

- Inspect existing fragments, templates, modules, documentation and tests first.
  Build new workflows by composing existing fragments. Add a new fragment only
  for missing behavior; do not copy existing discovery, validation or CLI logic.
  Apply the same rule inside fragments: call another fragment when its contract
  fits. A leaf that directly implements a single operation needs no artificial dependency.
- Only [filesystem fragments](library/internal/Fragments/FileSystem/) may perform
  direct filesystem I/O in fragment implementations. Other fragments must call
  them. If none meets the contract, add, document and test a filesystem fragment
  first. See the [filesystem boundary](.agent/policies/domain-guidance.md#filesystem-io-boundary).
- Before changing a fragment, state its [operation contract](.agent/policies/fragment-contracts.md#before-changing-a-fragment)
  and identify a check that would fail if the change were wrong. Verify the
  contract through the caller's entry point, not just by importing the module.
- Apply SOLID, DRY, explicit contracts, encapsulation and composition over
  inheritance. Prefer native PowerShell and official CLIs/SDKs over new frameworks.
- Keep each leaf operation focused; keep orchestration in compositions and
  `Composer.ps1`. A `.psm1` loader must not become a large implementation file.
- Use [Pipes and Filters](.agent/policies/fragment-contracts.md#pipes-and-filters)
  for queries: fetch structured records once, then select matching records
  downstream. Prefer `Where-Object` for a simple predicate.
- Preserve existing public paths, signatures, behavior and user-owned files.
  Ask before major architectural changes, new dependencies, or breaking changes.
- Use explicit target parameters, PowerShell 7.5+ and .NET 10 as established
  defaults; respect project-specific versions. Validate inputs before mutations.
- Honor `-WhatIf` and `-Confirm`; preserve clean pipeline output and forward
  verbose diagnostics when Composer logging is enabled. Fail visibly.
- Never run live tenant mutations, destructive operations, installs, deployments,
  or commits/pushes without the required authorization. Do not reset or clean
  a user's working tree. A design question is not approval to change it.
- For every `.ps1` and `.psm1` under `library/`, including tests and internal
  helpers, put `README-<ScriptBaseName>.md` in the script folder's `documentation/`
  subfolder. Keep folder indexes in place and guides outside `library/` beside their scripts.
- Mirror each tested source folder relative to `library/` under `library/tests/`,
  including `internal/Fragments/`. Keep repository-wide architecture checks and
  shared test dependencies at the test root. Keep each suite's guide in its
  own `documentation/` subfolder.
- Document and test every added or changed fragment. Report unverified results
  and assumptions honestly. Deliver a checked Git patch when requested.

## Repository-local policy index

Read these policies for implementation work:

| Policy | Purpose |
| --- | --- |
| [Architecture](.agent/policies/architecture.md) | Domain ownership, module layout, extension decisions |
| [Fragment contracts](.agent/policies/fragment-contracts.md) | Inputs, outputs, composition, logging, failures |
| [Domain guidance](.agent/policies/domain-guidance.md) | Filesystem, JSON, npm, .NET, query, concat, identity |
| [Safety and quality](.agent/policies/safety-and-quality.md) | Safe execution, tests, documentation, Git handoff |

Read the matching workflow instructions when performing that work:

| Task | Repository-local skill |
| --- | --- |
| Introduce a capability or new feature area | [Add feature area](.agent/skills/add-feature-area/SKILL.md) |
| Assemble, refactor or generate a composition | [Compose workflow](.agent/skills/compose-workflow/SKILL.md) |
| Add or maintain a template family or catalog | [Template catalog](.agent/skills/template-catalog/SKILL.md) |

Use the [change-review checklist](.agent/checklists/change-review.md) before
handoff. These are ordinary repository-local documents; explicitly read them
when applicable instead of assuming an AI runtime discovers `.agent/`.
