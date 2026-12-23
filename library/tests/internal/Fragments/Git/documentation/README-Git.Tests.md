# Git.Tests.ps1

## Description

Uses isolated local Git repositories to test staged/unstaged filtering, untracked paths, repository selection, nested project resolution, deduplication and error handling. No network or commits required.

## Samples

Ownership cases include a deleted descendant and a project at the repository root.
Inventory and change mapping are also checked before and after removing a staged generic MSBuild manifest.
Fixtures use the library's `New-Folder`, `New-File`, `Write-Json` and `Copy-File` functions.
Repository initialization and staging exercise `Invoke-GitCommand` against the temporary directory.

Run `.\Test-Library.ps1` from the repository root with Git and the pinned Pester module available.
