# Architecture.Tests.ps1

## Description

Local Pester checks for canonical entry points, guide locations and headings,
statically resolvable positional Join-Path calls, local Markdown links,
byte-identical script duplication, shared fragment module exports, strict JSON
object templates and the concat compatibility wrapper. Dynamic references are
verified by behavioral tests instead. The backup AGENTS_BAC.md is not an active
policy or documentation index. Concat runs only in a temporary fixture.

## Samples

From the repository root:

```powershell
.\Test-Library.ps1
```
