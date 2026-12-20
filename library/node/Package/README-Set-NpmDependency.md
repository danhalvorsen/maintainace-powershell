# Set-NpmDependency.ps1

## Description

Sets a dependency name and version/spec in an existing manifest. `-Kind Runtime` targets dependencies; `-Kind Development` targets devDependencies. Preserves unrelated fields and returns the manifest path. Does not run npm install. Supports WhatIf.

## Samples

Run samples from the library root. Replace example paths with your own.

### Set a runtime dependency

```powershell
.\node\Package\Set-NpmDependency.ps1 -Path C:\src\graph\packages\edge-module -Name "@graph/edge-abstract" -Version "workspace:*"
```

### Set a development dependency

```powershell
.\node\Package\Set-NpmDependency.ps1 -Path C:\src\graph -Name typescript -Version "5.9.3" -Kind Development
```
