# Remove-DotNetProjectReference.ps1

## Description

Removes one or more direct project references from the target project. Does not delete referenced projects or files. Returns the original target project path. Supports WhatIf.

The checkout script delegates to the [Remove-DotNetProjectReference fragment](../../../../internal/Fragments/DotNet/Projects/References/documentation/README-Remove-DotNetProjectReference.md).

## Samples

Run samples from the library root. Replace example paths with your own.

### Preview reference removal

```powershell
"C:\src\Example.Tests\Example.Tests.csproj" | .\dotnet\Projects\References\Remove-DotNetProjectReference.ps1 -Reference C:\src\Example.Domain\Example.Domain.csproj -WhatIf
```
