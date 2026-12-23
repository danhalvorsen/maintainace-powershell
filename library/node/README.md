# Node mono-repo quick start

This guide shows how to create a new web-development mono-repo in a chosen `<folder>` using the Node scripts in this repository.

## 1) Create the workspace skeleton

Run from the repository root:

```powershell
.\library\node\New-NpmWorkspace.ps1 `
  -Path "<folder>" `
  -Name "webdev-workspace" `
  -ApplicationName "webapp" `
  -Modules @("shared-ui","shared-config")
```

What this creates:
- root `package.json` configured as a workspace
- `application/`
- `packages/`
- shared `base.tsconfig.json`

Reference: [README-New-NpmWorkspace.md](./documentation/README-New-NpmWorkspace.md)

## 2) Add more packages/modules (optional)

```powershell
.\library\node\New-NpmModule.ps1 `
  -Root "<folder>" `
  -Name "feature-auth" `
  -PackageName "@webdev/feature-auth"
```

Reference: [README-New-NpmModule.md](./documentation/README-New-NpmModule.md)

## 3) Install dependencies

```powershell
.\library\node\Install-NpmDependencies.ps1 -Path "<folder>"
```

Reference: [README-Install-NpmDependencies.md](./documentation/README-Install-NpmDependencies.md)

## 4) Run package scripts

Run a script for one package:

```powershell
.\library\node\Invoke-NpmScript.ps1 `
  -Path "<folder>\packages\feature-auth" `
  -Name build
```

Reference: [README-Invoke-NpmScript.md](./documentation/README-Invoke-NpmScript.md)

## 5) Run build/test only for Git-changed packages (pnpm workflow)

```powershell
.\library\node\mono-repo\Invoke-PnpmChangedPackageScript.ps1 `
  -Root "<folder>" `
  -Script test `
  -StagedOnly
```

Use `-Script build` for build runs.

## Notes

- `<folder>` should be an absolute path, for example: `C:\src\webdev`.
- The changed-package runner is pnpm-specific and expects a compatible workspace layout.
- Use `-WhatIf` on setup scripts when you want a preview before creating/changing files.
