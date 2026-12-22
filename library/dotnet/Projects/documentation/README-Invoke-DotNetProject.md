# Invoke-DotNetProject.ps1

## Description

Dispatcher over one project operation at a time: AddPackage/RemovePackage, AddReference/RemoveReference, Build/Test or Query (Packages or References). Mutations/build/test return the project path for chaining. Package queries return a JSON report; reference queries return absolute referenced project paths. Query Packages defaults to no restore; -Restore is opt-in.

## Samples

Run samples from the library root. Replace example paths with your own.

### Compose project maintenance

```powershell
"C:\src\Example.Tests\Example.Tests.csproj" |
    .\dotnet\Projects\Invoke-DotNetProject.ps1 -AddPackage AwesomeAssertions -Version 9.6.0 |
    .\dotnet\Projects\Invoke-DotNetProject.ps1 -AddReference C:\src\Example.Domain\Example.Domain.csproj |
    .\dotnet\Projects\Invoke-DotNetProject.ps1 -Query References
```
