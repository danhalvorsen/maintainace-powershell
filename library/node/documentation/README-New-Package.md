# New-Package.ps1

## Description

Compatibility wrapper for New-NpmModule.ps1. Accepts a module name and an existing workspace root, defaulting to the current directory. Returns the package manifest path. Prefer the explicit New-NpmModule fragment for new compositions.

## Samples

Run samples from the library root. Replace example paths with your own.

### Add a module to a workspace

```powershell
.\node\New-Package.ps1 edge-module -Root C:\src\graph
```
