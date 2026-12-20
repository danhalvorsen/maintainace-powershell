# Install-NpmDependencies.ps1

## Description

Uses npm install for a package directory or manifest; `-Clean` invokes npm ci instead. Installation can access the network and change lockfiles/node_modules; ci requires a valid lockfile. Returns target manifest path, supports WhatIf. This is an explicit installation operation, not part of manifest CRUD.

## Samples

Run samples from the library root. Replace example paths with your own.

### Install workspace dependencies

```powershell
.\node\Install-NpmDependencies.ps1 -Path C:\src\graph
```

### Preview a clean install

```powershell
.\node\Install-NpmDependencies.ps1 -Path C:\src\graph -Clean -WhatIf
```
