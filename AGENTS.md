# Maintenance PowerShell — agent instructions

## Purpose

`maintainace-powershell` is a library of the smallest useful, independently
testable PowerShell fragments for **initial creation and ongoing maintenance**.
Compose reusable capabilities into workflows rather than introducing large,
project-specific scripts. User-specific workflows belong with their consuming
projects; general capabilities belong in this library.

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

- Inspect existing fragments, templates, modules, documentation and tests first.
  Reuse and extend existing capabilities. Do not duplicate implementation.
- Apply SOLID, DRY, explicit contracts, encapsulation and composition over
  inheritance. Prefer native PowerShell and official CLIs/SDKs over new frameworks.
- Keep each leaf operation focused; keep orchestration in compositions and
  `Composer.ps1`. A `.psm1` loader must not become a large implementation file.
- Preserve existing public paths, signatures, behavior and user-owned files.
  Ask before major architectural changes, new dependencies, or breaking changes.
- Use explicit target parameters, PowerShell 7.5+ and .NET 10 as established
  defaults; respect project-specific versions. Validate inputs before mutations.
- Honor `-WhatIf` and `-Confirm`; preserve clean pipeline output and forward
  verbose diagnostics when Composer logging is enabled. Fail visibly.
- Never run live tenant mutations, destructive operations, installs, deployments,
  or commits/pushes without the required authorization. Do not reset or clean
  a user's working tree. A design question is not approval to change it.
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
