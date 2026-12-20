# Get-Folder.ps1

## Description

Discovers directories beneath a directory, returning sorted absolute paths. `-Pattern` matches the directory name; `-Recurse` includes nested directories. Reparse-point entries are excluded.

## Samples

Run samples from the library root. Replace example paths with your own.

### Find abstract packages

```powershell
"C:\src\graph\packages" | .\folders\actions\Get-Folder.ps1 -Pattern "*-abstract"
```
