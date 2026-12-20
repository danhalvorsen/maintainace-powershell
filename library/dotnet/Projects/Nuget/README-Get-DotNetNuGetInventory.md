# Get-DotNetNuGetInventory.ps1

## Description

Composes Get-DotNetProject and Get-DotNetProjectPackage for a solution or root directory. Returns usage records, preserving multiple project/framework/version occurrences rather than silently deduplicating. -IncludeTransitive and -Restore are forwarded.

## Samples

Run samples from the library root. Replace example paths with your own.

### Inventory packages in a solution

```powershell
.\dotnet\Projects\Nuget\Get-DotNetNuGetInventory.ps1 -Path C:\src\platform\Platform.slnx -IncludeTransitive
```

### List unique package/version pairs

```powershell
.\dotnet\Projects\Nuget\Get-DotNetNuGetInventory.ps1 -Path C:\src\platform |
    Select-Object Package, ResolvedVersion | Sort-Object Package, ResolvedVersion -Unique
```
