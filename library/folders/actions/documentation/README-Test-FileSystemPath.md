# Test-FileSystemPath.ps1

## Description

Tests existence of a literal path, optionally requiring File or Folder. Returns one Boolean per input. It does not modify the filesystem.

This entry point delegates to the [Test-FileSystemPath function](../../../internal/Fragments/FileSystem/Actions/File/Query/documentation/README-Test-FileSystemPath.md).

## Samples

Run samples from the library root. Replace example paths with your own.

### Check whether a project exists

```powershell
"C:\src\example\Example.csproj" | .\folders\actions\Test-FileSystemPath.ps1 -Kind File
```
