# Remove-JsonValue.ps1

## Description

Removes a single nested object property. An already absent key is a no-op. Uses literal key segments and preserves other properties; returns the file path. Supports WhatIf.

## Samples

Run samples from the library root. Replace example paths with your own.

### Remove a script entry

```powershell
.\folders\json\Remove-JsonValue.ps1 -Path C:\src\example\package.json -Key @("scripts","old") -WhatIf
```
