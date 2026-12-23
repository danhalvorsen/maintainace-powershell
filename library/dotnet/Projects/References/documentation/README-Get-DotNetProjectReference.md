# Get-DotNetProjectReference.ps1

## Description

Lists direct outgoing project references through dotnet reference list. Accepts a project path through the pipeline and returns absolute referenced project paths. Does not compute reverse dependencies or transitive closure.

The checkout script delegates to the [Get-DotNetProjectReference fragment](../../../../internal/Fragments/DotNet/Projects/References/documentation/README-Get-DotNetProjectReference.md).

## Samples

Run samples from the library root. Replace example paths with your own.

### List direct referenced projects

```powershell
"C:\src\Example.Tests\Example.Tests.csproj" | .\dotnet\Projects\References\Get-DotNetProjectReference.ps1
```
