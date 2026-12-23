# Invoke-GitCommand

## Description

Runs Git without a pager in an explicit existing directory. The directory need not already be a working tree. Pass one string per argument; by default stdout is returned as lines. `-Raw` preserves embedded newlines and NUL separators. The shared [native command fragment](../../../Process/documentation/README-Invoke-NativeCommand.md) handles execution and failures. The command does not change the caller's location. It runs the supplied Git operation directly; callers are responsible for approval before mutations.

## Samples

`Invoke-GitCommand -RepositoryPath $PWD -Arguments @('status','--short')`
