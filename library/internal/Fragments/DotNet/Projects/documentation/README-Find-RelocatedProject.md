# Find-RelocatedProject

## Description

Searches explicit folders by exact project filename. Returns one verified path, nothing for no match, or throws for ambiguous matches. Skips links and build output directories.

## Samples

The missing filename is extracted with [Get-PathPart](../../../FileSystem/Paths/documentation/README-Get-PathPart.md); the original file need not exist.

`Find-RelocatedProject -MissingPath 'Old\Api.csproj' -SearchFolder 'C:\src\App'`
