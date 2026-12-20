# Remove-NpmDependency.ps1

## Description

Removes one named dependency only from the selected Runtime or Development map. Leaves other dependency maps and unrelated fields unchanged. Returns the manifest path; does not reconcile lockfiles. Supports WhatIf.

## Samples

Run samples from the library root. Replace example paths with your own.

### Preview removing a development dependency

```powershell
.\node\Package\Remove-NpmDependency.ps1 -Path C:\src\graph -Name typescript -Kind Development -WhatIf
```
