# Read-JsonFile.ps1

## Description

Reads a strict JSON object into a dictionary. Rejects invalid JSON, duplicate exact property names and non-object roots. Returns data, not a path. JSONC is not supported.

## Samples

Run samples from the library root. Replace example paths with your own.

### Read a package manifest

```powershell
$package = & .\folders\json\Read-JsonFile.ps1 -Path .\templates\modules\package.json
$package['name']
```
