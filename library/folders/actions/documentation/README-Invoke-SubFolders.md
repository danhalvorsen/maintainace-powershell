# Invoke-SubFolders.ps1

## Description

Runs a selected PowerShell script in each discovered subfolder. `-Recurse` includes nested folders; `-ScriptParameters` passes named arguments. The caller’s location is restored in finally, even after failure. Output is that of the invoked script; this compatibility helper temporarily changes the working directory.

## Samples

Run samples from the library root. Replace example paths with your own.

### Execute an existing script in subfolders

```powershell
$action = "C:\src\tools\Inspect-CurrentFolder.ps1"
.\folders\actions\Invoke-SubFolders.ps1 -BaseFolder C:\src\graph\packages -ScriptPath $action
```
