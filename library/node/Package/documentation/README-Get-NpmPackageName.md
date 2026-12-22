# Get-NpmPackageName.ps1

## Description

Reads the name in an existing package.json. Accepts a package directory or manifest via the pipeline and returns the name as data.

## Samples

Run samples from the library root. Replace example paths with your own.

### Read a package name

```powershell
"C:\src\graph\packages\edge-module" | .\node\Package\Get-NpmPackageName.ps1
```
