# Set-DotNetSolutionProject

## Description

Replace a literal C#, F# or VB member path in a `.sln` or `.slnx`. Keeps folder placement, IDs and other text intact. Does not move, rename or delete files. Old and new path arguments resolve from the caller's directory; the old file need not exist. Returns the solution path after applying. Supports preview and confirmation.

## Samples

`Set-DotNetSolutionProject -Solution $solution -OldProject $old -NewProject $new -WhatIf`
