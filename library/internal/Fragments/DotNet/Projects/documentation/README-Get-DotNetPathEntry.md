# Get-DotNetPathEntry

## Description

Reads supplied text without modifying files. Returns the decoded project path and its exact source span for solution members or literal MSBuild project references.

## Samples

`Get-DotNetPathEntry -Path $project -Text ([IO.File]::ReadAllText($project))`
