# Get-NewOutputPath

## Description

Resolves a literal filesystem destination and returns its absolute path without creating it.
Rejects existing destinations, missing parent directories and, if requested, an incorrect extension.
Callers must still disallow overwriting at write time.
Existence and parent-directory checks use the shared [filesystem predicate](../../Actions/File/Query/documentation/README-Test-FileSystemPath.md).

## Samples

`Get-NewOutputPath -Path '.\snapshot.bacpac' -Extension '.bacpac'`
