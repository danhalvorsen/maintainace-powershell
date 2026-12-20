# New-NpmPackageJson.ps1

## Description

Creates a missing package.json from a supplied JSON template, setting the name from the package folder name and optional scope such as @graph. Leaves existing manifests unchanged. Accepts and returns a package directory path so another folder-based fragment can follow. Supports WhatIf. Requires an existing folder and template.

## Samples

Run samples from the library root. Replace example paths with your own.

### Generate a missing package manifest

```powershell
"C:\src\graph\packages\edge-module" | .\node\Package\New-NpmPackageJson.ps1 -Template .\templates\modules\src-root\package.json -Scope "@graph"
```
