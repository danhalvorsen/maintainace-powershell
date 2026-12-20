# New-NpmModule.ps1

## Description

Adds a named module under packages/ in a supported existing workspace. `-Name` is the folder name and optional `-PackageName` is the npm name (including scope). Checks workspace name conflicts and delegates template creation. Returns package.json path. Supports WhatIf.

Optional -Profile and -ProfileVersion select a versioned Module template; defaults are module and 1.0.0.

## Samples

Run samples from the library root. Replace example paths with your own.

### Add a scoped module

```powershell
.\node\New-NpmModule.ps1 -Root C:\src\graph -Name edge-module -PackageName "@graph/edge-module"
```

### Select a versioned template profile

```powershell
.\node\New-NpmModule.ps1 -Root 'C:\src\workspace' -Name compact -Profile module-src-root -WhatIf
```
