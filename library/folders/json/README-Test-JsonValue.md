# Test-JsonValue.ps1

## Description

Tests whether a literal nested JSON object property exists. Returns Boolean, distinguishing existing JSON null properties from absent properties. Does not mutate the file.

## Samples

Run samples from the library root. Replace example paths with your own.

### Check a dependency key

```powershell
.\folders\json\Test-JsonValue.ps1 -Path C:\src\graph\packages\edge-module\package.json -Key @("dependencies","@graph/edge-abstract")
```
