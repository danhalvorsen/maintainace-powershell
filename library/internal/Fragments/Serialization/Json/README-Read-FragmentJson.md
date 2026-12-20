# Read-FragmentJson.ps1

## Description

Defines the exported strict JSON object reader. Validates JSON and duplicate keys, preserves string dates and returns an IDictionary. File-level CRUD fragments delegate to it.

## Samples

Run samples from the library root. Replace example paths with your own.

### Read a template object

```powershell
Import-Module .\internal\Fragment.psm1 -Verbose:$false
$doc = Read-FragmentJson -Path .\templates\modules\package.json
$doc['name']
```
