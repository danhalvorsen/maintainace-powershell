# Get-PathPart

## Description

Extracts a literal filesystem path's `Name` (default), `BaseName` (without the final extension), `Extension` (including the dot), or `Parent`. Accepts pipeline input. Uses native platform path separators and does not expand wildcards, access the filesystem or require the path to exist. A trailing directory separator is ignored. A volume root has its own name and no parent.

## Samples

```powershell
Import-Module .\library\internal\Fragment.psm1
'src/Accounts.Api.csproj' | Get-PathPart -Part BaseName  # Accounts.Api
```
