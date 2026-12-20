# Test-PowerShellModule.ps1

## Description

Returns one Boolean per input name indicating whether a local module (optionally the exact version) can be discovered. Reuses Get-PowerShellModule; no import or network access.

## Samples

From the repository root:

```powershell
'Pester' | .\library\powershell\Modules\Test-PowerShellModule.ps1 -RequiredVersion 5.9.0
```
