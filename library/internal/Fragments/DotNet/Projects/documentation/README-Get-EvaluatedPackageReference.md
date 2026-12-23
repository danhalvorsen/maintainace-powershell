# Get-EvaluatedPackageReference

## Description

Emits the names and requested versions of direct NuGet references for one evaluation. Uses override, explicit, then central versions. Does not resolve installed versions or contact a feed.

## Samples

`Get-EvaluatedPackageReference -Evaluation $evaluation`

Pipe one or more evaluations through the projection, then filter the records:

```powershell
Get-DotNetProjectEvaluation $project | Get-EvaluatedPackageReference | Where-Object Name -eq 'Example'
```

Use `Get-DotNetProjectInfo` instead when the enclosing framework identity is needed.
