# New-NpmPackage.ps1

## Description

Initializes a template-backed Workspace, Program or Module package. The package name is bound to the manifest; appropriate TypeScript config and minimal src/index.ts are copied for non-workspace packages, plus src/test directories. Existing compatible files are preserved. Module and Program configurations require the shared base config at the expected relative workspace location. Returns package.json path. Supports WhatIf.

Profiles are selected by -Profile and -ProfileVersion; absent Profile resolves the baseline profile for Kind. A profile changes only initial templates; existing files are preserved.

## Samples

Run samples from the library root. Replace example paths with your own.

### Create a module using the default library templates

```powershell
.\node\New-NpmPackage.ps1 -Path C:\src\graph\packages\edge-abstract -Name "@graph/edge-abstract" -Kind Module
```

### Select a versioned template profile

```powershell
.\node\New-NpmPackage.ps1 -Path 'C:\src\workspace\packages\module' -Name module -Kind Module -Profile module-src-root -WhatIf
```
