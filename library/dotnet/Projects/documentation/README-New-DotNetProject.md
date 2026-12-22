# New-DotNetProject.ps1

## Description

Creates a .NET SDK project using an explicit target directory and template type (such as classlib, console or xunit). Derives name from the folder unless -Name is supplied; defaults to net10.0 and C#. Supports F# and VB when the template supports them. Existing matching project files are preserved; restore is opt-in with -Restore. Returns the absolute project file path. Supports WhatIf.

## Samples

Run samples from the library root. Replace example paths with your own.

### Create a library

```powershell
.\dotnet\Projects\New-DotNetProject.ps1 -Path C:\src\Example.Domain -Type classlib
```

### Create a console project

```powershell
.\dotnet\Projects\New-DotNetProject.ps1 -Path C:\src\Example.Cli -Type console -Framework net10.0
```
