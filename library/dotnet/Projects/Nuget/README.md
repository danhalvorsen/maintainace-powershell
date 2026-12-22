# NuGet fragments

```powershell
.\Add-NuGetPackage.ps1 AwesomeAssertions 9.6.0
.\Add-NuGetPackage.ps1 Scrutor
.\Add-NuGetPackage.ps1 FluentValidation

".\Identity.Tests.csproj" |
    .\Add-NuGetPackage.ps1 -PackageName AwesomeAssertions -Version 9.6.0 |
    .\Get-NuGetPackage.ps1
```

Package listing defaults to no restore; use `-Restore` if explicitly desired.
Add/remove target the project via the .NET CLI, including its central package
management rules. An omitted version lets NuGet resolve a version; pin versions
for repeatable composition.

## Script documentation

- [Add-NuGetPackage.ps1](documentation/README-Add-NuGetPackage.md)
- [Get-DotNetNuGetInventory.ps1](documentation/README-Get-DotNetNuGetInventory.md)
- [Get-DotNetProjectPackage.ps1](documentation/README-Get-DotNetProjectPackage.md)
- [Get-NuGetPackage.ps1](documentation/README-Get-NuGetPackage.md)
- [Remove-NuGetPackage.ps1](documentation/README-Remove-NuGetPackage.md)
