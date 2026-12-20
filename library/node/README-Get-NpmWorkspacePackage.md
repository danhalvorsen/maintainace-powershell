# Get-NpmWorkspacePackage.ps1

## Description

Discovers package.json files in the supported workspace layout (application and immediate packages/*). `-IncludeRoot` also includes the root manifest. Emits absolute manifest paths, not package objects.

## Samples

Run samples from the library root. Replace example paths with your own.

### Find all package manifests

```powershell
"C:\src\graph" | .\node\Get-NpmWorkspacePackage.ps1 -IncludeRoot
```
