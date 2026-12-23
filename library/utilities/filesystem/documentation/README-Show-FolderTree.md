# Show-FolderTree.ps1

## Description

Wraps the `tree` command to print a visual directory tree for a folder. By
default it lists directories only. Use `-IncludeFiles` to include files and
`-Ascii` to force ASCII tree characters.

## Samples

```powershell
.\library\utilities\filesystem\Show-FolderTree.ps1 -Path C:\src\project
.\library\utilities\filesystem\Show-FolderTree.ps1 -Path C:\src\project -IncludeFiles -Ascii
```
