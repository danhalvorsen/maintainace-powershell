# New-JsonFile.ps1

## Description

Creates a JSON object file from an IDictionary. Requires an existing destination parent and refuses to overwrite a file. Returns the absolute file path. Supports WhatIf.

## Samples

Run samples from the library root. Replace example paths with your own.

### Create a package manifest

```powershell
.\folders\json\New-JsonFile.ps1 -Path C:\src\example\package.json -Value ([ordered]@{ name="example"; private=$true })
```
