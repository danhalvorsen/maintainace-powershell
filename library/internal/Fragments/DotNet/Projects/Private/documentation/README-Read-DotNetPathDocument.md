# Read-DotNetPathDocument

## Description

Reads a solution or project file, retaining original text and detected encoding for a subsequent edit plan. No writes.

## Samples

The filesystem text reader supplies the encoding and text; this adapter retains the planner's `Original` field.

Inside the module: `$doc = Read-DotNetPathDocument $path`
