# Set-NpmModuleAbstractDependency.ps1

## Description

Applies the naming policy `<name>-module` → sibling `<name>-abstract`. Resolves the counterpart’s declared npm name and delegates the requested version/spec and Runtime/Development kind to Set-NpmDependency. Excludes folders not ending in -module, and does not remove existing dependencies from abstract packages. Defaults to `workspace:*` for pnpm; set an appropriate version range for npm. Returns changed module manifest paths.

## Samples

Run samples from the library root. Replace example paths with your own.

### Wire module dependencies

```powershell
"C:\src\graph\packages" | .\folders\actions\Get-Folder.ps1 |
    .\node\Package\Set-NpmModuleAbstractDependency.ps1 -Verbose
```

### Preview using an npm version range

```powershell
"C:\src\graph\packages\edge-module" | .\node\Package\Set-NpmModuleAbstractDependency.ps1 -Version "*" -WhatIf
```
