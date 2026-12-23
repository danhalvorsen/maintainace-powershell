# Get-GitDotNetProjectFile

## Description

Lists existing tracked and non-ignored untracked C#, F#, VB and generic MSBuild projects in the working tree. Returns absolute paths; excludes `bin`, `obj`, `artifacts` and `node_modules`. Linked paths are rejected. Does not modify the index.

## Samples

Git filters at the source using pathspecs built from [Get-DotNetProjectExtension](../../../../DotNet/Projects/documentation/README-Get-DotNetProjectExtension.md).

`Get-GitDotNetProjectFile -RepositoryPath .`
