# Resolve-DotNetSolutionMember

## Description

Resolves one recorded member against explicit search folders. Reports old and current paths and whether outgoing references should be searched. Unmatched out-of-scope members emit nothing; missing required or ambiguous destinations fail.

## Samples

Inside the module: `Resolve-DotNetSolutionMember $solution $entry $roots $comparison $index`, where the planner's lazy index is evaluated only for a missing member.
