# Get-FragmentSolution.ps1

## Description

Defines the exported Get-FragmentSolution function. Validates an existing .sln or .slnx file and returns its absolute path.

## Samples

Run samples from the library root. Replace example paths with your own.

### Resolve a solution

```powershell
Import-Module .\internal\Fragment.psm1 -Verbose:$false
Get-FragmentSolution -Path C:\src\Example\Example.slnx
```
