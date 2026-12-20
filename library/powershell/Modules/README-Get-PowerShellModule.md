# Get-PowerShellModule.ps1

## Description

Returns locally discoverable PSModuleInfo records ordered by descending version and path. Name is exact; RequiredVersion optionally selects an exact version. No import or network access. No records if unavailable.

## Samples

From the repository root:

```powershell
& .\library\powershell\Modules\Get-PowerShellModule.ps1 Pester -RequiredVersion 5.9.0
```
