# Move-File

## Description

Moves a file to a new destination path. Supports preview/confirmation and
returns the destination path on success.

## Samples

```powershell
Import-Module .\library\internal\Fragment.psm1
Move-File -Path C:\temp\source.txt -Destination C:\temp\target.txt
```
