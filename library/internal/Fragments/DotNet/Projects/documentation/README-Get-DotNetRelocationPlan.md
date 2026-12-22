# Get-DotNetRelocationPlan

## Description

Plans solution and member reference repairs without writing. Returns one record per changed file. Collect the entire result before applying; missing or ambiguous required targets are errors.

## Samples

`$plan = @(Get-DotNetRelocationPlan -Solution 'C:\src\App\App.slnx' -SearchFolder 'C:\src\App')`
