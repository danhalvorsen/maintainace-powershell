# Resolve-DotNetEntryPath

## Description

Resolves a literal path stored in a project or solution relative to the owning file. Accepts MSBuild backslash separators even on non-Windows platforms; no existence requirement.

## Samples

Inside the module: `Resolve-DotNetEntryPath $owner $entry.Value`
