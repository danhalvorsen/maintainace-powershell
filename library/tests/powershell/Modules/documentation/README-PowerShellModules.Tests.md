# PowerShellModules.Tests.ps1

## Description

Isolated Pester tests for exact-version local discovery, boolean tests, installation no-op, dry-run behavior, downgrade prevention and module import. Uses a temporary module fixture and restores the process module path; no remote installation or repository access.

## Samples

From the repository root:

```powershell
pnpm test
```
