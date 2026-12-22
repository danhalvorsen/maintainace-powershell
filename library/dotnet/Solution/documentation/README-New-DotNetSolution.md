# New-DotNetSolution.ps1

## Description

Creates a solution at the requested .sln or .slnx path using dotnet new sln with the matching format. Existing files are preserved. Returns the absolute solution path and supports WhatIf.

## Samples

Run samples from the library root. Replace example paths with your own.

### Create an SLNX solution

```powershell
.\dotnet\Solution\New-DotNetSolution.ps1 -Path C:\src\Example\Example.slnx
```
