# PowerShell fragment contracts

## Public API

Use approved verb-noun names, `[CmdletBinding()]`, explicit typed parameters,
input validation, and `process` blocks where pipeline behavior requires them.
Target explicit resources; resolve sibling scripts and templates relative to
`$PSScriptRoot`. Resolve user paths literally (including spaces and wildcard-like
characters), following the documented target-path contract. Avoid changing the
caller's location; restore it in `finally` if compatibility requires a change.

A fragment is analogous to `ITask<TIn, TOut>`: adjacent stages require compatible
input/output contracts, not a universal result wrapper. Use pipeline binding by
value or by property name as appropriate. Document cardinality and errors.
`[OutputType()]` and `PSTypeName` are metadata, not runtime type enforcement.

| Operation | Success output |
| --- | --- |
| Path discovery | One verified absolute path per item in stable order |
| Path creation or update | Verified absolute target path, including confirmed no-op |
| Path removal | No deleted path |
| Query | Actual structured value, boolean or domain record |
| Plan | Structured proposed operations without applying changes |

Preserve established contracts. A query that changes the data type ends a path
pipeline unless a compatible subsequent fragment or adapter consumes its data.
For directory/API relationships use semantic identifiers (`TenantId`, `UserId`,
`GroupId`, `ApplicationObjectId`) instead of ambiguous `Id` when joining records.
Do not introduce a universal result envelope merely for logging. Distinguish
missing resources, conflicts, no-op and actual failures.

## Before changing a fragment

- Describe the job in one sentence: given which input, return which output
  (including zero or multiple matches), with what errors and side effects?
  Name the existing operation that fits, or the specific behavior it lacks.
  Use the script's guide and tests for this; no separate design document is needed.
- Choose the owner by responsibility, not line count. Reading a file inventory,
  indexing paths, and resolving a unique match are distinct jobs. A workflow
  coordinating those jobs owns when to fetch and how long to reuse the index.
  A lookup advertised as operating on supplied records must not secretly fetch
  them or populate a caller-owned hashtable on a cache miss. If lazy acquisition
  is needed, make that behavior explicit at the composition boundary.
- Before substituting a helper, compare the contracts that matter to the
  caller: literal paths, hidden entries, link traversal, exclusions, ordering,
  duplicates, and errors. If they differ, preserve the old behavior or obtain
  approval for the change; documenting a difference alone is not compatibility.

## Pipes and Filters

Separate **what records exist** from **which records a caller wants**. A fetch
stage takes an explicit source and emits one structured object per record.
A filter accepts those objects and emits the matching originals, in input order.
It does not refetch, mutate, format, or turn a read error into an empty result.
Projection (changing the object shape) is a different stage.

For example, after importing the fragment module, use an existing MSBuild evaluation:

```powershell
Get-EvaluatedPackageReference -Evaluation $evaluation |
    Where-Object { $_.Name -like 'Microsoft.Extensions.*' }
```

Use `Where-Object` for one-off selection. Extract a named `Select-<DomainRecord>`
fragment only for a meaningful, reusable domain rule. Give it a
`ValueFromPipeline` parameter and a `process` block; test it with in-memory
records, including empty input and no matches. A feature may compose fetch,
filter, and action, but the filter must also work without invoking the feature.

This does not require fetching an entire database, tenant, or repository.
Keep source scope, access restrictions, and efficient provider-side predicates
at the source. Preserve existing query parameters; do not make a local filter
an excuse to broaden what a command reads.

## Composer and diagnostic streams

`Composer.ps1` is the existing composition entry point. Its `-Logging` switch
controls verbose diagnostics. Pass `-Verbose` deliberately to child fragments;
use `Write-Verbose` for progress. Never write status messages or formatted tables
to the success stream. Do not merge streams. Logging disabled does not suppress
warnings or errors. Do not alter global preference variables. Capture native CLI
output where necessary and preserve structured machine-readable query output.
Check native process exit codes immediately; fail with actionable terminating
errors. Do not log credentials, access tokens or secret-bearing values even when
verbose logging is enabled.

## Side effects and repeatability

Validate before changing resources. Use `SupportsShouldProcess` and a meaningful
target/action on mutations. Honor `-WhatIf` and `-Confirm` standalone and in
compositions. A composition may gate dependent steps together, while individual
leaves must remain safe standalone. Dry runs must not emit fabricated created
paths or execute later stages that assume nonexistent resources. Discovery must
not mutate its target. Initial creation is safely repeatable; preserve existing
source files and fail on conflicts rather than silently overwriting them.
Maintenance changes only the specified resource/property. Never imply an entire
multi-fragment workflow is transactional; report partial results and failures.
