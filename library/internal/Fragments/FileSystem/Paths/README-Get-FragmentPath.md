# Get-FragmentPath.ps1

## Description

Defines the exported Get-FragmentPath function. Resolves a PowerShell filesystem target to an absolute path and optionally requires it to exist. Rejects non-filesystem providers. Load it through Fragment.psm1.

## Samples

Run samples from the library root. Replace example paths with your own.

### Resolve a target path

```powershell
Import-Module .\internal\Fragment.psm1 -Verbose:$false
Get-FragmentPath -Path .\templates\modules\package.json -Existing
```
