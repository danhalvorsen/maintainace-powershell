# Set-DotNetProjectReference

## Description

Replace matching literal direct `ProjectReference` includes in one project. Conditions, child metadata, and unrelated items remain unchanged. Relative arguments resolve from the caller's directory. The old file need not exist; the new one must exist. Returns the owner path after applying. Supports preview and confirmation.

## Samples

`Set-DotNetProjectReference -Project $app -OldReference $old -NewReference $new -WhatIf`
