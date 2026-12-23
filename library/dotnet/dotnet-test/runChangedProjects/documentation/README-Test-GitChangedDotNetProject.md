# Test-GitChangedDotNetProject.ps1

## Description

Delegates to the [module command](../../../Commands/documentation/README-Test-GitChangedDotNetProject.md), which composes `Get-GitChange`, `Resolve-GitProject -Type DotNet` and `Test-DotNetProject`.
Runs `dotnet test` once per nearest owning `.csproj`, `.fsproj`, `.vbproj` or `.proj`,
including when the manifest itself changed. By default it does not search for downstream test projects.
A non-test project can complete without running any tests.

Use **`-DependentTests`** to run only changed tests and tests that reference a changed project
directly or transitively. A changed project file seeds that exact project; other changed files
seed their nearest .NET owners. Selection uses MSBuild's evaluated project references in the
current configuration, including per-target-framework evaluations, not folder or filename
conventions. The graph covers tracked and non-ignored untracked projects in this repository,
not other checkouts or NuGet dependencies. Repository-wide build settings with no owning project
do not automatically select all tests. `-WhatIf` evaluates projects to preview the selection but
does not run test targets. Only evaluate trusted checkouts.

By default this considers staged, unstaged and untracked files. Use `-StagedOnly` or
`-UnstagedOnly` to filter, or `-BaseBranch main` to compare committed `HEAD` with
its merge base. Git selects **which projects**; the tests always use the current working tree.
Projects are tested from the repository root, even if invoked from elsewhere. Use `-NoRestore`
for already restored projects, `-Verbosity` to set `dotnet test --verbosity`, and `-Verbose`
for wrapper diagnostics. Only run tests on trusted code.
Success emits each completed project path; no matches emit nothing. A failure stops the run.

## Samples

From the library repository, preview the selected projects, then run them:

```powershell
$testChanged = '.\library\dotnet\dotnet-test\runChangedProjects\Test-GitChangedDotNetProject.ps1'
& $testChanged -RepositoryPath 'C:\src\App' -WhatIf
& $testChanged -RepositoryPath 'C:\src\App' -Verbose
& $testChanged -RepositoryPath 'C:\src\App' -Verbosity minimal
& $testChanged -RepositoryPath 'C:\src\App' -BaseBranch main -DependentTests -WhatIf
```
