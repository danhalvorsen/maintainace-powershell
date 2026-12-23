# Test-GitChangedDotNetProject.Tests.ps1

## Description

Creates an isolated Git working tree using the library fragments. Real, package-free `dotnet test` targets verify staged selection, deduplication, preview safety, verbosity forwarding and failure propagation.

## Samples

Dependency-mode cases stage a single manifest and exercise direct, transitive and unrelated tests with real MSBuild references and test targets.

The suite also checks the outer module's dependency and export surface, and exercises both module and checkout invocations.

Run `.\Test-Library.ps1 -IncludeDotNet` with the pinned Pester module installed.
