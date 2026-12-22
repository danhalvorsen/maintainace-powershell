# Test-FileSystemPath

## Description

Tests existence of a literal path, optionally requiring File or Folder. Returns one Boolean per input. It does not modify the filesystem.

## Samples

Run samples from the library root. Replace example paths with your own.

### Check whether a project exists

```powershell
Import-Module .\internal\Fragment.psm1
"C:\src\example\Example.csproj" | Test-FileSystemPath -Kind File
```
