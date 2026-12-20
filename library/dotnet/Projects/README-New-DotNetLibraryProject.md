# New-DotNetLibraryProject.ps1

## Description

Delegates class library creation to New-DotNetProject. A directory may be supplied through -Path or the pipeline; no argument means current directory. Returns the created or existing project path. Defaults to .NET 10.

## Samples

Run samples from the library root. Replace example paths with your own.

### Initialize an existing directory

```powershell
"C:\src\Example.Domain" | .\dotnet\Projects\New-DotNetLibraryProject.ps1
```
