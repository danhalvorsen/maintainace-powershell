# ProjectInfo.Tests.ps1

## Description

Uses real MSBuild evaluation to check framework-specific project kind, project references and central NuGet versions. No package restore or network connection is required.
Also tests empty and multi-evaluation package pipelines with in-memory records.
Filename cases check missing paths, mixed case, and the opt-in generic project extension without MSBuild.

## Samples

Run `.\Test-Library.ps1 -IncludeDotNet` from the repository root.
