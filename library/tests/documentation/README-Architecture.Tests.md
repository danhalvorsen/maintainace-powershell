# Architecture.Tests.ps1

## Description

Local Pester checks for canonical entry points, guide locations and headings,
statically resolvable positional Join-Path calls, local Markdown links,
byte-identical script duplication, shared fragment module exports, strict JSON
object templates and the concat compatibility wrapper. Dynamic references are
verified by behavioral tests instead. The backup AGENTS_BAC.md is not an active
policy or documentation index. Concat runs only in a temporary fixture.
The filesystem boundary check scans all production fragment trees, including Node's. It flags common direct I/O cmdlets, file/stream types
and file redirection in non-filesystem fragment source. It is not a sandbox.

ARCH004 checks production feature scripts under `library/` (excluding
internal code, fragment implementations, tests and templates). It rejects
statically named operations that are neither known fragment/feature entry
points nor approved orchestration commands. It also reports selected native
.NET I/O, process, regex and serialization types and file redirection.
Failures include the relative path, line and operation. No existing violation
is suppressed. Dynamic invocation targets, inline regex operators and
arbitrary member calls are not resolved by this initial static rule.
The check does not prove semantic equivalence or provide a sandbox.

ARCH004 can run in optional baseline mode by setting
`ARCH004_BASELINE=1` (and optionally `ARCH004_BASELINE_PATH`).
Baseline entries are identified by `RuleId`, `File`, `Operation` and
normalized `Context` (line numbers are diagnostic only). In this mode:
new identities fail, missing baseline identities are reported as resolved,
and duplicate baseline identities fail baseline validation.

## Samples

From the repository root:

```powershell
.\Test-Library.ps1
```
