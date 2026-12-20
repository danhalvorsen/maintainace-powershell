# DotNetProject.ps1

## Description

Compatibility wrapper for New-DotNetProject.ps1 using positional Type and Name. Creates the named project in a same-named directory relative to the current working directory. Returns project path; prefer the explicitly targeted New-DotNetProject in new compositions.

## Samples

Run samples from the library root. Replace example paths with your own.

### Create a library from the current directory

```powershell
.\dotnet\Projects\DotNetProject.ps1 classlib Example.Domain
```
