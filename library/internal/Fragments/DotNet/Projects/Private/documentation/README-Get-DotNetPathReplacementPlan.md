# Get-DotNetPathReplacementPlan

## Description

Plans an explicit replacement of a literal project path in one file. Rejects a missing old entry, an existing distinct destination, or a reference to the owner itself. Does not write.

## Samples

Inside the module: `Get-DotNetPathReplacementPlan $solution $oldProject $newProject`
