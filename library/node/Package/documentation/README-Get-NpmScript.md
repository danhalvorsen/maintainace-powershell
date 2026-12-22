# Get-NpmScript.ps1

## Description

Reads the scripts map or a single script by `-Name` from an existing package manifest. Returns data, not a manifest path. Does not execute npm scripts.

## Samples

Run samples from the library root. Replace example paths with your own.

### Inspect the build script

```powershell
.\node\Package\Get-NpmScript.ps1 -Path C:\src\graph\packages\edge-module -Name build
```
