# Get-NpmDependency.ps1

## Description

Reads the dependencies or devDependencies map using `-Kind Runtime|Development`. Optional `-Name` selects one dependency; missing values are allowed. Returns JSON data rather than a package path.

## Samples

Run samples from the library root. Replace example paths with your own.

### Query a development dependency

```powershell
.\node\Package\Get-NpmDependency.ps1 -Path C:\src\graph -Kind Development -Name typescript
```
