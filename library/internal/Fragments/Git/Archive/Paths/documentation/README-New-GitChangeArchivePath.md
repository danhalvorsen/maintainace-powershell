# New-GitChangeArchivePath

## Description

Returns a new `.zip` destination for a Git change archive. If `DestinationPath`
is supplied, it validates that path as a new zip output. Otherwise it builds a
timestamped file name in the current temporary folder.

## Samples

```powershell
Import-Module .\library\internal\Fragment.psm1
$root = Get-GitRoot .
New-GitChangeArchivePath -RepositoryRoot $root
New-GitChangeArchivePath -RepositoryRoot $root -DestinationPath 'C:\temp\repo-changes.zip'
```
