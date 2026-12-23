# Test-GitChangedDotNetProject.ps1

## Description

Compatibility entry point preserved for existing callers.
The canonical path is now:

`.\library\dotnet\dotnet-test\runChangedProjects\Test-GitChangedDotNetProject.ps1`

This script forwards all arguments to that canonical entry point.

## Samples

```powershell
.\library\dotnet\dotnet-test\run-test-on-projects-that-is-git-changed\Test-GitChangedDotNetProject.ps1 -RepositoryPath C:\src\app -WhatIf
```
