# Get-DotNetProjectEvaluation

## Description

Queries MSBuild once for a single-target project, or once per target framework after discovering a multitarget project. Emits evaluated properties and items without restoring or building. Evaluate trusted projects only.

## Samples

`$evaluations = @(Get-DotNetProjectEvaluation $project)`
