# Find-DependentDotNetTestProject

## Description

Builds a reverse project-reference graph from explicit candidate project paths. Starting from the changed projects, emits each reachable test project once, including a changed test itself. Does not execute tests. Graph traversal is limited to supplied candidates and tolerates cycles.

## Samples

`Find-DependentDotNetTestProject -ChangedProject $changedPaths -CandidateProject $repositoryProjects`
