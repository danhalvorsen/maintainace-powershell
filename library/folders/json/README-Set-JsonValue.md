# Set-JsonValue.ps1

## Description

Writes a nested JSON object property by literal key segments. `-Mode Upsert` adds or replaces; Create rejects existing keys and Update requires existing keys. Creates missing parent objects when allowed, preserves unrelated data, normalizes formatting and returns the file path. Supports WhatIf.

## Samples

Run samples from the library root. Replace example paths with your own.

### Set one npm script

```powershell
.\folders\json\Set-JsonValue.ps1 -Path C:\src\example\package.json -Key @("scripts","check") -Value "tsc --noEmit"
```
