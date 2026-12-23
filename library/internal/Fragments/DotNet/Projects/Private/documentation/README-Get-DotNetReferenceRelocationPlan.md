# Get-DotNetReferenceRelocationPlan

## Description

Plans outgoing reference repairs for one member using the completed old-to-new solution map, the owner's original location and explicit search roots. Emits nothing when no paths change. Does not write.

## Samples

Inside the module: `Get-DotNetReferenceRelocationPlan $project $members $roots $index`, using the planner's lazy index only for unresolved references.
