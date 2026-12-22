# Assert-NpmWorkspaceName.ps1

## Description

Rejects a package name already used by another manifest in the workspace; ignores the supplied target. No success output.

## Samples

From the repository root:

```powershell
Import-Module .\library\node\Internal\Npm.psd1 -DisableNameChecking
Assert-NpmWorkspaceName -Root 'C:\src\workspace' -Name 'example' -Target 'C:\src\workspace\packages\example'
```
