# Get-DotNetTestDependencyInfo

## Description

Queries MSBuild's evaluated properties and items without invoking restore, build or test targets. Returns `Project`, `IsTest` and absolute `References`. For `TargetFrameworks` projects, includes inner evaluations so framework-specific references count. Uses `IsTestProject` or `IsTestingPlatformApplication`, with a `Microsoft.NET.Test.Sdk` package reference fallback if `IsTestProject` is unset. Requires a trusted project, compatible SDK and any imports needed for evaluation.

## Samples

This graph adapter aggregates the framework records from [Get-DotNetProjectInfo](README-Get-DotNetProjectInfo.md); project classification and dependency evaluation are shared.

`Get-DotNetTestDependencyInfo -Project '.\src\App.Tests\App.Tests.csproj'`
