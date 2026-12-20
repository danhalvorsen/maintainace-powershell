# .NET fragments

Use `Projects/New-DotNetProject.ps1 -Path <folder> -Type classlib` for generic
creation and the convenience wrappers for class libraries and xUnit.
Use `Solution/New-DotNetSolution.ps1 -Path <file.slnx>` to create a solution.
Project/solution dispatchers delegate to independent leaves.

See the root README and AGENTS.md for path contracts, logging and examples.
