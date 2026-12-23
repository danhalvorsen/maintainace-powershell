# Get-Solution.ps1

## Description

Defines the exported Get-Solution function. Validates an existing .sln or .slnx file and returns its absolute path.

## Samples

File existence is checked through `Test-FileSystemPath` before accepting the solution extension.

Run samples from the library root. Replace example paths with your own.

### Resolve a solution

```powershell
Import-Module .\internal\Fragment.psm1 -Verbose:$false
Get-Solution -Path C:\src\Example\Example.slnx
```
