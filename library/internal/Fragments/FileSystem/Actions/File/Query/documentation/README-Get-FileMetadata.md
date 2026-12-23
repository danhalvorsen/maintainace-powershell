# Get-FileMetadata

## Description

Returns basic metadata for an existing file path, including size, timestamps,
attributes and link/read-only flags.

## Samples

```powershell
Import-Module .\library\internal\Fragment.psm1
Get-FileMetadata -Path C:\temp\file.txt
```
