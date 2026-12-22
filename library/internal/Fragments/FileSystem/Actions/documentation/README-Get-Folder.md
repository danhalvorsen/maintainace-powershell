# Get-Folder

## Description

Discovers directories beneath a directory, returning sorted absolute paths. `-Pattern` matches the directory name; `-Recurse` includes nested directories. Reparse-point entries are excluded.

## Samples

Run samples from the library root. Replace example paths with your own.

### Find abstract packages

```powershell
Import-Module .\internal\Fragment.psm1
"C:\src\graph\packages" | Get-Folder -Pattern "*-abstract"
```
