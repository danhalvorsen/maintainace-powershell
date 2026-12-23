# Get-RelocationFileIndex

## Description

Indexes the paths from `Get-TreeFile` by literal filename across explicit search folders. Prunes generated directories before descent. Duplicate paths from overlapping roots count once; distinct paths sharing a name remain separate.

## Samples

Inside the module: `$index = Get-RelocationFileIndex $roots`
