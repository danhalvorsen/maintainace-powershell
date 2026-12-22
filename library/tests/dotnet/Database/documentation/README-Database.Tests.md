# Database.Tests.ps1

## Description

Offline tests of the schema extract command: default directory and single-file output,
schema-only CLI arguments, pipeline output, preview and existing destination protection.
BACPAC cases check unfiltered and selected-table exports, export-to-import piping,
rejection of empty table selections, overwrite protection, and read-only previews.
No database connection or global tool installation is required.

## Samples

Run `.\Test-Library.ps1` from the repository root with its pinned Pester version installed.
