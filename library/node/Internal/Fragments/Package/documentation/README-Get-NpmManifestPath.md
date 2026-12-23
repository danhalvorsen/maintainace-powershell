# Get-NpmManifestPath.ps1

## Description

Resolves an existing package directory or package.json file to an absolute manifest path; throws otherwise.
File and directory checks delegate to the shared filesystem fragments.

## Samples

From the repository root:

```powershell
Import-Module .\library\node\Internal\Npm.psd1 -DisableNameChecking
Get-NpmManifestPath -Path 'C:\src\example'
```
