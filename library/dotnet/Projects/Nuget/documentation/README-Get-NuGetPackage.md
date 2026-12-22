# Get-NuGetPackage.ps1

## Description

Returns the .NET CLI package-list JSON report object (output schema version 1). -IncludeTransitive adds transitive packages; -Restore explicitly enables restore. Defaults to no restore and requires usable restore assets. Preserves per-framework requested and resolved versions in the report.

## Samples

Run samples from the library root. Replace example paths with your own.

### Query packages without restoring

```powershell
"C:\src\Example.Domain\Example.Domain.csproj" | .\dotnet\Projects\Nuget\Get-NuGetPackage.ps1 -IncludeTransitive
```
