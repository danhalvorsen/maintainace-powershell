# Assert-UniqueJsonKeys.ps1

## Description

Defines a private recursive validator over System.Text.Json.JsonElement. Rejects duplicate exact object keys and traverses arrays. The loader does not export this function; it is called by Read-FragmentJson.

## Samples

Run samples from the library root. Replace example paths with your own.

### Validate through the public reader

```powershell
Import-Module .\internal\Fragment.psm1 -Verbose:$false
Read-FragmentJson -Path .\templates\modules\package.json
```
