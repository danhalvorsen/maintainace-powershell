# Solution composition

```powershell
".\Platform.slnx" |
    .\Invoke-DotNetSolution.ps1 -Add ".\Identity.Domain\Identity.Domain.csproj" |
    .\Invoke-DotNetSolution.ps1 -Add ".\Identity.Tests\Identity.Tests.csproj" |
    .\Invoke-DotNetSolution.ps1 -Remove ".\Legacy\Legacy.csproj" |
    .\Invoke-DotNetSolution.ps1 -Query "*"
```

Supports .sln and .slnx. Mutations return the solution path; the query returns
absolute project paths. Removal never deletes source files. The facade delegates
to Add-, Remove- and Get-DotNetSolutionProject.ps1.

## Script documentation

- [Add-DotNetSolutionProject.ps1](documentation/README-Add-DotNetSolutionProject.md)
- [Get-DotNetSolutionProject.ps1](documentation/README-Get-DotNetSolutionProject.md)
- [Invoke-DotNetSolution.ps1](documentation/README-Invoke-DotNetSolution.md)
- [New-DotNetSolution.ps1](documentation/README-New-DotNetSolution.md)
- [Remove-DotNetSolutionProject.ps1](documentation/README-Remove-DotNetSolutionProject.md)
- [Refresh solution projects after folder changes](documentation/README-Update-DotNetSolutionAfterModificationFolders.md)
