# Get-DotNetRelocationPlan

## Description

Plans solution and member reference repairs without writing. Returns one record per changed file. Collect the entire result before applying; missing or ambiguous required targets are errors.

## Samples

The planner owns one lazy inventory per invocation; filename matching itself does not scan.

The planner first resolves solution members and checks destination uniqueness. It then uses the complete member map to plan reference edits, including references from unchanged projects to moved projects. Both phases reuse the same filename index, built only if a missing path needs a search.

`$plan = @(Get-DotNetRelocationPlan -Solution 'C:\src\App\App.slnx' -SearchFolder 'C:\src\App')`
