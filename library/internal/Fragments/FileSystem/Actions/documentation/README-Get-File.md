# Get-File

## Description

Discovers file paths under an existing directory. `-Pattern` matches the filename with PowerShell wildcards; `-Recurse` adds nested directories. Emits sorted absolute paths and excludes reparse-point entries. It does not apply a custom directory-pruning policy.

## Samples

`-IncludeFileLinks` includes file reparse-point entries without requesting traversal of directory links. The default still excludes them.

Run samples from the library root. Replace example paths with your own.

### Discover TypeScript files

```powershell
Import-Module .\internal\Fragment.psm1
"C:\src\graph\packages" | Get-File -Pattern "*.ts" -Recurse
```
