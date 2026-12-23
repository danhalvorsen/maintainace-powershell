# .NET fragments

Use `Projects/New-DotNetProject.ps1 -Path <folder> -Type classlib` for generic
creation and the convenience wrappers for class libraries and xUnit.
Use `Solution/New-DotNetSolution.ps1 -Path <file.slnx>` to create a solution.
Project/solution dispatchers delegate to independent leaves.

The module exports `Add`, `Get`, `Set` and `Remove` operations for `DotNetSolutionProject`
and `DotNetProjectReference`. [`Set-DotNetSolutionProject`](../internal/Fragments/DotNet/Solutions/documentation/README-Set-DotNetSolutionProject.md)
and [`Set-DotNetProjectReference`](../internal/Fragments/DotNet/Projects/References/documentation/README-Set-DotNetProjectReference.md)
replace relationship paths without deleting projects.

[Build only Git-changed solution projects](Commands/documentation/README-Build-GitChangedSolutionProject.md) selects build targets without invoking tests.

For the two test commands, import the [outer .NET module](documentation/README-MaintenancePowerShell.DotNet.md)
once. Its manifest loads the internal fragments; callers do not need a separate fragment import.
The existing test script paths continue to work without prior setup.

The module also exports [Get-DotNetProjectInfo](../internal/Fragments/DotNet/Projects/documentation/README-Get-DotNetProjectInfo.md) for project kinds, project references and direct NuGet dependencies by framework.

[Test Git-changed .NET projects](dotnet-test/run-test-on-projects-that-is-git-changed/documentation/README-Test-GitChangedDotNetProject.md) runs `dotnet test` once per owning project.

Use [Export-SqlDatabaseSchema](Database/documentation/README-Export-SqlDatabaseSchema.md)
to save SQL Server schema snapshots without table data.

See the root README and AGENTS.md for path contracts, logging and examples.
