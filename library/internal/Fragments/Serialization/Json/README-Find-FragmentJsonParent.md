# Find-FragmentJsonParent.ps1

## Description

Defines the exported nested-property helper. Resolves the parent dictionary for a sequence of literal key segments. -Create creates missing objects; -AllowMissing returns no parent for a missing path. Rejects non-object intermediate values. Changes are only in memory until a writer is called.

## Samples

Run samples from the library root. Replace example paths with your own.

### Inspect a nested parent dictionary

```powershell
Import-Module .\internal\Fragment.psm1 -Verbose:$false
$value = [ordered]@{ dependencies = [ordered]@{ pkg = "1.0.0" } }
Find-FragmentJsonParent -Object $value -Key @("dependencies","pkg")
```
