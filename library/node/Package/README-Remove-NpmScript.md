# Remove-NpmScript.ps1

## Description

Removes a specified script from package.json. Preserves unrelated scripts and fields, returns the manifest path, and does not execute scripts. Supports WhatIf.

## Samples

Run samples from the library root. Replace example paths with your own.

### Preview removing a script

```powershell
.\node\Package\Remove-NpmScript.ps1 -Path C:\src\graph\packages\edge-module -Name legacy-build -WhatIf
```
