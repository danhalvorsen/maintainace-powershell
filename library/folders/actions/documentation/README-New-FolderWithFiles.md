# New-FolderWithFiles.ps1

## Description

Compatibility wrapper around Insert-File.ps1. Accepts a folder path and source file paths, creates the directory when needed and leaves existing files alone. Returns the folder path. Prefer Insert-File.ps1 for new compositions.

## Samples

Run samples from the library root. Replace example paths with your own.

### Create and populate a folder

```powershell
.\folders\actions\New-FolderWithFiles.ps1 -FolderName C:\src\example -Files .\templates\modules\package.json
```
