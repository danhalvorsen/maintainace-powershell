# Test-GitChangedDotNetProject.ps1

## Description

Delegates to the [module command](../../../Commands/documentation/README-Test-GitChangedDotNetProject.md), which composes `Get-GitChange`, `Resolve-GitProject -Type DotNet` and `Test-DotNetProject`.
Runs `dotnet test` once per nearest owning `.csproj`, `.fsproj`, `.vbproj` or `.proj`,
including when the manifest itself changed. It does not search for downstream test projects.
A non-test project can complete without running any tests.

By default this considers staged, unstaged and untracked files. Use `-StagedOnly` or
`-UnstagedOnly` to filter, or `-BaseBranch main` to compare committed `HEAD` with
its merge base. Git selects **which projects**; the tests always use the current working tree.
Projects are tested from the repository root, even if invoked from elsewhere. Use `-NoRestore`
for already restored projects and `-Verbose` for CLI output. Only run tests on trusted code.
Success emits each completed project path; no matches emit nothing. A failure stops the run.

## Samples

From the library repository, preview the selected projects, then run them:

```powershell
$testChanged = '.\library\dotnet\dotnet-test\run-test-on-projects-that-is-git-changed\Test-GitChangedDotNetProject.ps1'
& $testChanged -RepositoryPath 'C:\src\App' -WhatIf
& $testChanged -RepositoryPath 'C:\src\App' -Verbose
```
