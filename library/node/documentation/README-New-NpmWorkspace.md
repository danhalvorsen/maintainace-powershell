# New-NpmWorkspace.ps1

## Description

Initializes a private npm workspace with root package.json, shared base.tsconfig.json, application/ and packages/. `-Modules` creates named modules, `-ApplicationName` and `-Name` override defaults. Preserves compatible existing configuration; no implicit npm install. Returns root directory. Supports WhatIf.

Optional -ModuleProfile and -ModuleProfileVersion select the template for newly created modules. Invalid profiles are rejected before workspace creation.

## Samples

Run samples from the library root. Replace example paths with your own.

### Create graph workspace

```powershell
.\node\New-NpmWorkspace.ps1 -Path C:\src\graph -Name graph -Modules @("edge-abstract","edge-module")
```

### Select a versioned template profile

```powershell
.\node\New-NpmWorkspace.ps1 -Path 'C:\src\workspace' -Name workspace -Modules compact -ModuleProfile module-src-root -WhatIf
```
