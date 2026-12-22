# Npm.psm1

## Description

Thin loader for the three npm internal functions. Npm.psd1 declares the exact exports. The loader imports the shared Fragment.psm1 helper module by a repository-relative path; it performs no resource mutation.

## Samples

From the repository root:

```powershell
Import-Module .\library\node\Internal\Npm.psd1 -DisableNameChecking
Assert-NpmPackageName -Name '@graph/example'
```
