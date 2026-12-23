# New-DotNetPathEditPlan

## Description

Converts parsed path spans and absolute destinations into a per-file plan. It applies replacements in descending offset order, retaining the surrounding text and escaping XML attribute values.

## Samples

Inside the module: `New-DotNetPathEditPlan $doc $edits`
