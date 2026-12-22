# Json.Tests.ps1

## Description

Tests the JSON operations under `library/folders/json` with Pester TestDrive
fixtures. Covers literal property names, null and missing values, invalid input,
preservation of unrelated data, and dry runs.

## Samples

From the library root:

```powershell
Invoke-Pester -Path .\tests\folders\json\Json.Tests.ps1
```
