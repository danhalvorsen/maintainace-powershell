# Fragment.psm1

## Description

Composition root for shared capability functions after the fragment migration. Recursively validates one declaration per .ps1 file, rejects duplicate names, loads all definitions and exports non-Private functions. Private directory segments are excluded from the module export surface. Import this module rather than executing function-definition files directly.

## Samples

Run samples from the library root. Replace example paths with your own.

### Import shared functions

```powershell
Import-Module .\internal\Fragment.psm1 -Verbose:$false
Get-Command -Module Fragment
```
