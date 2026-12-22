# Update-PowerShellModule.ps1

## Description

Requires an existing module, refuses downgrade, leaves an exact current version unchanged, and delegates a requested higher version to the install fragment. Old versions are retained side-by-side. Returns one local PSModuleInfo or no record on declined mutation. Explicit repository and exact stable target version are required.

## Samples

From the repository root:

```powershell
.\library\powershell\Modules\Update-PowerShellModule.ps1 Pester -Version 5.9.0 -Repository PSGallery -WhatIf
```
