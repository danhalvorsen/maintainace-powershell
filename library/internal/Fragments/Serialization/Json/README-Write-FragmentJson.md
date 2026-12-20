# Write-FragmentJson.ps1

## Description

Defines the exported JSON writer. Serializes an IDictionary, writes to a same-directory temporary file and moves it to the target. Parent must exist; overwrite requires -Replace. This infrastructure function does not implement ShouldProcess; use New-JsonFile or Set-JsonValue for user-facing operations.

## Samples

Run samples from the library root. Replace example paths with your own.

### Compose with the safer public script

```powershell
.\folders\json\New-JsonFile.ps1 -Path C:\src\example\package.json -Value ([ordered]@{name="example"})
```
