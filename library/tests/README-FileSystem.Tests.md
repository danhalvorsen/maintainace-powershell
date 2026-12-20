# FileSystem.Tests.ps1

## Description

Pester tests for filesystem creation, preservation, removal dry runs, root deletion safety and strict JSON CRUD. Uses isolated TestDrive fixtures. Run through Pester; it is not a production fragment.

## Samples

Run samples from the library root. Replace example paths with your own.

### Run filesystem and JSON tests

```powershell
Invoke-Pester -Path .\tests\FileSystem.Tests.ps1
```
