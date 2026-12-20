# Invoke-DotNetSolution.ps1

## Description

Dispatcher over Add, Remove and Query operations. Supports optional SolutionFolder for Add. Mutations return the absolute solution path; Query is a terminal operation returning project paths. Delegates all work to the dedicated solution fragments.

## Samples

Run samples from the library root. Replace example paths with your own.

### Compose solution maintenance

```powershell
"C:\src\Example\Example.slnx" |
    .\dotnet\Solution\Invoke-DotNetSolution.ps1 -Add C:\src\Example\Core\Core.csproj |
    .\dotnet\Solution\Invoke-DotNetSolution.ps1 -Query "*"
```
