# Write-TextFile

## Description

Stages text in the target directory using the supplied encoding (default:
UTF-8 without a BOM). `Create` refuses an existing target; `CreateOrReplace`
publishes whether or not it exists; `ReplaceExisting` requires an existing
file and uses file replacement rather than a move. The parent must exist.
Supports preview and confirmation. Emits no output; write failures propagate.

## Samples

`Write-TextFile -Path $document.Path -Text $updated -Encoding $document.Encoding -Mode ReplaceExisting -WhatIf`
