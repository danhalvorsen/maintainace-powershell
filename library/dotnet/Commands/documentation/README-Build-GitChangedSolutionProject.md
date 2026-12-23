# Build-GitChangedSolutionProject

## Description

Builds the intersection of Git-changed .NET projects and the selected `.sln` or `.slnx` membership. A changed project file selects that exact project; other changed files select their nearest owning projects. The Git repository is inferred from the solution directory, not the caller's location. Each selected member is passed once to `dotnet build`; no test command is run.

By default, staged, unstaged and untracked changes count. Use `-StagedOnly`, `-UnstagedOnly` or `-BaseBranch main` to narrow selection. Builds use the current working tree. A change to the selected solution or to any `.props`, `.targets`, `global.json` or `NuGet.Config` in the Git query selects every solution member once. This conservative fallback does not try to evaluate which projects import a shared file. A successful build emits its absolute project path; no matches emit nothing. Failures stop the run. Only build trusted code.

Normally MSBuild may build referenced dependencies. Use `-NoDependencies` to prevent this when referenced outputs are already available; use `-NoRestore` if packages are restored. `-WhatIf` lists selected targets without running builds.

## Samples

```powershell
Import-Module .\library\dotnet\MaintenancePowerShell.DotNet.psd1
Build-GitChangedSolutionProject -Solution 'C:\src\App\App.slnx' -WhatIf
Build-GitChangedSolutionProject -Solution 'C:\src\App\App.slnx' -NoDependencies -Verbose
```
