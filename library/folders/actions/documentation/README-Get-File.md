# Get-File.ps1

## Description

Discovers file paths under an existing directory. `-Pattern` matches the filename with PowerShell wildcards; `-Recurse` adds nested directories. Emits sorted absolute paths and excludes reparse-point entries. It does not apply a custom directory-pruning policy.

This entry point delegates to the [Get-File function](../../../internal/Fragments/FileSystem/Actions/File/Query/documentation/README-Get-File.md).

## Samples

Run samples from the library root. Replace example paths with your own.

### Discover TypeScript files

```powershell
"C:\src\graph\packages" | .\folders\actions\Get-File.ps1 -Pattern "*.ts" -Recurse
```
