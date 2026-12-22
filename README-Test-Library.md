# Test-Library.ps1

## Description

Validates repository-owned PowerShell scripts, modules and manifests, then runs the exact Pester version configured in library/tests/dependencies.psd1 from `library/tests/`. An empty or unsuccessful test run fails. Local .NET integration tests are opt-in via `-IncludeDotNet`. Dependencies are not installed implicitly. Run pnpm run setup to initialize them.

## Samples

The runner uses [the shared module presence check](library/powershell/Modules/documentation/README-Test-PowerShellModule.md)
before importing Pester in the runner's scope.

Run samples from the repository root. Replace example paths with your own.

### Run syntax and unit tests

```powershell
.\Test-Library.ps1
```

### Include .NET integration

```powershell
.\Test-Library.ps1 -IncludeDotNet
```
