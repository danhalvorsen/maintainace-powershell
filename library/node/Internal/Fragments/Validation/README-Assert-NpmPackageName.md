# Assert-NpmPackageName.ps1

## Description

Validates the existing npm package-name contract. No output on success; throws on invalid names.

## Samples

From the repository root:

```powershell
Import-Module .\library\node\Internal\Npm.psd1 -DisableNameChecking
Assert-NpmPackageName -Name '@graph/example'
```
