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
