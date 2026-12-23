# Get-DotNetSolutionProject.ps1

## Description

Lists projects in a .sln or .slnx solution using dotnet sln list. Optional -Query is a wildcard filter applied to absolute output project paths. Emits those absolute paths for other project fragments to consume.

The checkout script delegates to the [Get-DotNetSolutionProject fragment](../../../internal/Fragments/DotNet/Solutions/documentation/README-Get-DotNetSolutionProject.md).

## Samples

Run samples from the library root. Replace example paths with your own.

### Find test projects

```powershell
"C:\src\Example\Example.slnx" | .\dotnet\Solution\Get-DotNetSolutionProject.ps1 -Query "*Tests*"
```
