# Get-DotNetProject.ps1

## Description

Discovers supported C#, F# and Visual Basic projects under a directory, in a .sln/.slnx solution, or validates an explicitly supplied project file extension. Returns absolute project paths. Directory exclusions filter discovered paths; the existing filesystem traversal is not pruned by this query. Delegates solution discovery to Get-DotNetSolutionProject and directory discovery to Get-File.

## Samples

Directory and explicit-file lookup use the same filename predicate; neither includes generic `.proj` files.

Run samples from the library root. Replace example paths with your own.

### Find projects under a root

```powershell
.\dotnet\Projects\Get-DotNetProject.ps1 -Path C:\src\platform
```

### Find projects in a solution

```powershell
"C:\src\platform\Platform.slnx" | .\dotnet\Projects\Get-DotNetProject.ps1
```
