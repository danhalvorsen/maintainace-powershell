# Test-GitChangedDotNetProject.Tests.ps1

## Description

Creates an isolated Git working tree using the library fragments. Real, package-free `dotnet test` targets verify staged selection, deduplication, preview safety and failure propagation.

## Samples

The suite also checks the outer module's dependency and export surface, and exercises both module and checkout invocations.

Run `.\Test-Library.ps1 -IncludeDotNet` with the pinned Pester module installed.
