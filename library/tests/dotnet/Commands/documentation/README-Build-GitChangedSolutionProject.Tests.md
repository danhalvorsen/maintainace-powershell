# Build-GitChangedSolutionProject.Tests.ps1

## Description

An isolated Git repository and MSBuild targets check solution membership, staged selection, deduplication, preview safety and build-only execution.
Staging shared build properties broadens selection to all members, not to projects outside the solution.

## Samples

Run `.\Test-Library.ps1 -IncludeDotNet` with the pinned Pester module.
