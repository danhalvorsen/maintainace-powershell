# Get-GitRoot

## Description

Returns the absolute filesystem root of the Git working tree containing `-RepositoryPath` (default: current directory). Fails outside a working tree. Does not change location.

## Samples

Uses [Invoke-GitCommand](../../Command/documentation/README-Invoke-GitCommand.md) to query Git from the supplied directory.

```powershell
Import-Module .\library\internal\Fragment.psm1
Get-GitRoot -RepositoryPath .\library
```
