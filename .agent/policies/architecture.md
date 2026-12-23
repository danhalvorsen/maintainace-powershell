# Architecture and capability ownership

## Design principle

A fragment performs the smallest meaningful, independently testable operation.
A composition connects compatible contracts to perform a workflow. A wrapper
may dispatch to reusable leaves but must not repeat the leaves' logic. Keep
business or domain rules out of shared transport and serialization helpers.

```text
Consuming workflow -> Composer / composition -> domain fragments
                                          -> internal helpers -> native CLI / SDK
```

## Domain organization

| Area | Responsibility |
| --- | --- |
| `library/folders/actions/` | File/directory discovery, traversal, create, lookup, copy, insert, remove |
| `library/folders/json/` | Structured JSON read, create, get, set, remove and presence checks |
| `library/node/` | npm projects, workspaces, packages, dependencies and scripts |
| `library/dotnet/Projects/` | Project discovery, creation, build, test, NuGet and references |
| `library/dotnet/Solution/` | Solution discovery and project membership operations |
| `library/internal/` | Shared implementation details, including nested `Fragments/` |
| `library/internal/Fragments/Azure/` | Shared Azure sign-in, subscription and context helpers |
| `library/azure/entra-id/` | Major user-facing Entra operations only (e.g. create, modify or delete an app registration); sole home for template-driven Entra workflow entry points |
| `library/internal/Fragments/Azure/entra-id/` | Small reusable Entra functions consumed by features, not workflow entry points |
| `library/internal/Fragments/Azure/graphApi/` | Reusable Microsoft Graph API operations; keep Entra feature policy out of this layer |
| `library/templates/` | Reusable configuration and source templates, grouped by owning capability |
| `library/templates/bicep/` | Bicep sources, example inputs and snapshots; Entra templates live under `azure-entra-id/` |
| `library/tests/` | Isolated unit, contract and composition tests |
| `library/certificates/` | Certificate lifecycle; existing root path is a compatibility wrapper |
| `library/powershell/Modules/` | Explicit version discovery, repository operations and session import |
| `library/concat/` | Repository snapshot selection and writing |

Names and casing above describe the current baseline; verify the actual tree. New domains belong under `library/`. The repository root is not the library root.
VS operations normally belong to .NET; VS Code settings normally belong to
filesystem/JSON unless a capability has independent editor semantics.

Proposed extension areas include `library/query/` and `library/catalog/`.
Introduce them only when requested, using the
add-feature-area workflow. Do not create empty areas or introduce a new domain
merely to relocate a generic helper. Prefer adding a sub-capability to the
existing owner. Keep domain semantics separate from technical providers.

## Modules and physical fragmentation

For approved new reusable function collections, use separate `.ps1` function
implementation files in capability subfolders, a small `.psm1` loader and a
`.psd1` manifest with explicit public exports and dependencies. A loader can
load nested files in a deliberate, deterministic order; do not blindly export
all discovered functions. Private helpers are not public APIs.

Standalone executable `.ps1` fragments are also valid and are existing public
entry points. Do not dot-source an executable script to import functions; its
body may run. Do not convert an entire domain to modules without approval.
Preserve old entry points through thin delegating wrappers when migration is
necessary and test both invocation modes. Module import must not create files,
connect to services, install packages or otherwise modify external resources.

### Distribution contract

Deliver the public commands as a versioned PowerShell module. An explicit
current-user installation must place it in a standard user module directory
on `$env:PSModulePath`, where PowerShell can auto-load it on first use. Do not
edit the user's profile. Exported commands and existing script entry points
must share the same implementation.

**Acceptance test:** After installing for a test user, start `pwsh -NoProfile`
outside the checkout. Without changing directory, modifying `$env:PSModulePath`,
or calling `Import-Module`, invoke an exported command by name, pipe its output
to a second exported command, and verify the resulting value.

## Dependency and extension rules

**ARCH004 — Feature composition.** User-facing feature scripts under
`library/` compose reusable fragments and other checked feature entry points.
Do not implement native resource operations in features. If an operation
has no compatible fragment, implement and test the missing fragment first.
Basic PowerShell control flow, pipeline composition, parameter mapping,
path assembly, module loading and reporting remain orchestration.
The first architecture check covers statically named commands and selected
direct .NET operation types; dynamic targets and arbitrary member calls
require further analysis. A passing check is not proof of full compliance.


- Prefer small interfaces/contracts, explicit dependencies and composition over
  inheritance, globals, service locators and implicit state. Introduce a new
  abstraction only for a demonstrated extension point or substitution need.
- Keep runtime composition, template discovery, text rendering, generated code
  and resource execution distinct. Apply OCP by adding focused strategies or
  templates rather than repeatedly editing a central dispatcher.
- Preserve user-specific conventions as explicit opt-in inputs, not global
  defaults. Prefer native types where suitable.
- Before changing public contracts, directory structure, target versions or
  dependencies, explain the impact and obtain owner approval.
