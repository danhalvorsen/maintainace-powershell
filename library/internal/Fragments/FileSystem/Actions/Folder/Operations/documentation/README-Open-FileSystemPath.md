# Open-FileSystemPath

## Description

Opens an existing file or folder path with the system shell (`Invoke-Item`) and
returns the resolved absolute path.

## Samples

```powershell
Import-Module .\library\internal\Fragment.psm1
Open-FileSystemPath -Path C:\temp
```
