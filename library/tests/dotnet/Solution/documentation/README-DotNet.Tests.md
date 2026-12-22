# DotNet.Tests.ps1

## Description

Opt-in DotNetIntegration Pester cases for .sln/.slnx creation, project membership query and removal without deleting source. Requires a .NET SDK and uses local temporary directories. Run through the test runner with -IncludeDotNet.

## Samples

The refresh cases also check folder selection, missing projects, preview safety,
and preservation of logical folder placement in both solution formats.
Relocation cases move a real dependency, verify preview/apply/repeat, and build the repaired solution.

Run samples from the library root. Replace example paths with your own.

### Run .NET integration from the test runner

```powershell
..\Test-Library.ps1 -IncludeDotNet
```
