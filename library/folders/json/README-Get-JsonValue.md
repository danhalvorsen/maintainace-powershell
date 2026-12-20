# Get-JsonValue.ps1

## Description

Reads a nested property by literal key segments. A missing property throws unless `-AllowMissing` is set. Returns the property value; use Test-JsonValue for presence when a value may be JSON null. Does not navigate array indices.

## Samples

Run samples from the library root. Replace example paths with your own.

### Read a literal scoped dependency name

```powershell
.\folders\json\Get-JsonValue.ps1 -Path C:\src\graph\packages\edge-module\package.json -Key @("dependencies","@graph/edge-abstract")
```
