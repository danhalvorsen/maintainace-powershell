# ConvertFrom-GitStatusRecord

## Description

Projects NUL-delimited Git porcelain v1 status text into working-tree change records without running Git or filtering. A rename or copy reports its destination. Empty status emits nothing.

## Samples

Inside the module: `ConvertFrom-GitStatusRecord $raw $root | Where-Object IsStaged`
