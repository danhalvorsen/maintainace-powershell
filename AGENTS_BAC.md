# Maintenance PowerShell Library


## Architectural intention

Read [README_maintainace-powershell.md](README_maintainace-powershell.md)
before introducing new capabilities or feature areas.


## Purpose and scope

Maintain a library of the smallest useful, independently testable PowerShell fragments.
Compose those fragments into workflows for initial creation and ongoing maintenance.
This is not a collection of monolithic scaffolding scripts.

The three capability domains are:

- `folders/`: filesystem operations and reusable JSON CRUD.
- `node/`: Node.js, npm workspaces, package manifests and TypeScript modules.
- `dotnet/`: .NET projects, solutions, NuGet and project references.

Visual Studio belongs to the .NET domain. VS Code settings and other editor files
are filesystem/JSON operations; editor-specific compositions may live with their
owning domain. Do not add a fourth domain for a shared implementation detail.

## Non-negotiable design rules

1. One fragment has one responsibility. A leaf performs one filesystem, JSON or CLI
   operation. A workflow delegates to leaves; do not duplicate their implementation.
2. Use explicit parameters, including the target. Avoid implicit working directory,
   environment mutation, global variables, service locators and hidden dependencies.
   No-argument convenience scripts may resolve the current directory once and
   delegate to an explicitly targeted fragment.
3. Prefer native PowerShell commands and official npm/.NET CLIs over reimplementing
   them. Shared technical infrastructure belongs in `internal/`, not in a new
   business domain.
4. Resolve sibling scripts and templates relative to `$PSScriptRoot`, not the
   caller's current directory. Treat paths with spaces and wildcard characters
   literally. Resolve target paths to absolute filesystem paths.
5. Use verb-noun filenames with approved PowerShell verbs where practical.
   Use `[CmdletBinding()]`, explicit parameter types and validation. Keep names
   descriptive and public contracts small. Preserve established public contracts
   through delegating wrappers where practical.
6. Target PowerShell 7.5+ (strict JSON string preservation), Windows and cross-platform
   paths, and .NET 10 by default. New dependencies must be explicit and justified.
7. Validate arguments before mutations. Use terminating errors, check native
   process exit codes immediately, and never mask or silently ignore failures.
   Do not claim a multi-fragment workflow is transactional.
8. Avoid destructive defaults. Do not overwrite existing user files or recurse
   when deleting without an explicit request. Use `SupportsShouldProcess` on
   mutations; honor `-WhatIf` and `-Confirm`. Never output a nonexistent target as
   if it had been created. Do not follow directory links implicitly.
9. Initialization must be safely repeatable. Maintenance changes only the
   explicitly requested target/property. Fail on conflicting existing state rather
   than silently replacing it. Never delete a source project when removing its
   solution membership or reference.
10. Do not silently upgrade versions, install tools, run network-dependent
    installation, or modify global/editor/user configuration.

## Pipeline contract and composition

- Target paths accept pipeline input by value. Creation/add/update fragments return
  the absolute target path on success (including a verified no-op).
- Discovery returns absolute paths, one per item, in stable order. Those paths
  can be consumed by another fragment without changing the working directory.
- Queries return typed data (paths, booleans, JSON objects), not formatted tables.
  A query that changes the data type is terminal for a path pipeline.
- Deletion fragments emit no deleted path. Distinguish missing targets, no-op and
  errors according to the documented operation.
- Diagnostic messages must use the verbose stream. Warnings and errors are
  independent of logging. Do not write status messages to the success stream.
- An orchestration script passes explicit arguments and composes ordered actions.
  Use parameter-set facades only as dispatchers; leaf operations remain reusable.
- A workflow may perform a single ShouldProcess gate before composing a set of
  dependent leaf operations; individual leaf operations remain safe standalone.
  Dry runs do not fabricate paths or execute downstream actions that require them.

### Logging

`Composer.ps1` is the composition root. Its `-Logging` switch controls verbose
diagnostics for all nested fragments. Forward `-Verbose` explicitly when invoking
children and use `Write-Verbose` for progress. Do not set global preferences.
Do not merge streams into the success stream. Capture native CLI output and
forward diagnostic lines to the verbose stream; preserve structured query output
and native failures. Logging disabled never means errors disabled.

Do not introduce persistent file logging or log secrets (credentials, tokens or
environment contents) unless explicitly requested.

## FileSystem and JSON

Maintain separate leaves for folder/file creation, lookup, existence and deletion,
file copying, and JSON creation/read/query/set/remove. `Get-Folder.ps1` is the
preferred discovery fragment. `Invoke-SubFolders.ps1` is a compatibility
orchestration helper; any temporary location change must be restored in finally.

JSON CRUD operates on strict JSON, not JSONC. Use an explicit array of literal
property names for nested keys (npm scopes and dots are not path separators).
Do not conflate JSON null with an absent key; use Test-JsonValue for presence. Preserve unrelated values, key case,
arrays and nested objects. Document that formatting may be normalized; JSONC
requires a separate capability. Validate before writing and replace via a
same-directory temporary file. Concurrent writes to one file are unsupported;
callers must serialize them. Do not edit JSON with regex or string replacement.

## NPM / TypeScript

Use reusable manifest operations for package name, dependencies, devDependencies
and scripts. Each is a wrapper around JSON CRUD. Dependency edits alone do not
modify node_modules or package-lock.json; use an explicit npm install operation
to reconcile them. Do not hand-edit package lockfiles.

### Initial creation

Target project layout:

```text
<root-folder>/
  package.json
  base.tsconfig.json
  application/
    package.json
    tsconfig.json
    src/
    test/
  packages/
    module1/
      package.json
      tsconfig.json
      src/
      test/
    moduleN/
      ...
```

The root is a private npm workspace; `application/` is one program by default,
and `packages/*` contains reusable modules. Package names and directory names
are separate concepts (scoped npm package names may contain a slash).

Required template sources, relative to the library root:

- `templates/program/package.json` -> application/package.json
- `templates/modules/package.json` -> packages/<module>/package.json
- `templates/program/base.tsconfig.json` -> root/base.tsconfig.json
- `templates/program/tsconfig.json` -> application/tsconfig.json
- `templates/modules/tsconfig.json` -> packages/<module>/tsconfig.json
- `templates/workspace/package.json` -> root/package.json

The last two are additional explicit templates, not embedded JSON strings.
Root and application manifests are separate. Module/program tsconfig extends
the shared root base config by a relative path. The two index.ts templates create
minimal compilable entry points without imposing a test framework. Set the generated package name
before writing the new manifest. Do not overwrite existing manifests/templates
on reinitialization. Application and module directory creation is composed
from filesystem leaves; initialization performs no implicit npm install.

### Maintenance

Discover existing packages; add/remove/query package properties, dependencies
and scripts; install dependencies or run an npm script only on explicit request.
Adding a module must not rewrite other modules. Preserve unknown manifest keys,
custom scripts and existing TypeScript configuration. No automatic migration or
publishing of packages. Do not assume a build-order graph or a test runner.

## .NET and Visual Studio

Support .sln and .slnx using official dotnet sln operations. Separate individual
solution add/remove/list operations and project creation, reference add/remove/
list, NuGet package add/remove/list, build and test. The previous Invoke-DotNet*
entry points may dispatch to these reusable fragments. Solution queries produce
absolute project paths, even when the solution is outside the current directory.

Use .NET 10 defaults and allow explicit alternatives on generic project creation.
The library and xUnit convenience compositions delegate to generic project
creation. The xUnit composition explicitly adds AwesomeAssertions 9.6.0 through
the NuGet fragment; do not duplicate package-installation commands. Package
queries use machine-readable output where supported. Preserve central package
management and solution folders; never hand-edit generated MSBuild/lock files
when the CLI can do the operation.

## Quality gates for agents

- Read this file and the affected existing scripts before editing. Prefer small
  extensions to changing existing contracts. Ask before major structural or
  version decisions. Do not create unrelated scripts or replace user files.
- Test fragments independently with Pester using isolated temporary directories.
  Cover spaces, wildcard-like path names, missing resources, no-op initialization,
  failure propagation, dry-run, preservation of unrelated JSON and clean pipeline
  output with logging both enabled and disabled.
- Test workflow composition end-to-end with local fixture projects and mock or
  stub native tools when necessary. Network/integration tests are opt-in.
- Run PowerShell parser checks on every added/modified script, Pester and
  `git diff --check`; report unavailable tools/tests honestly. Provide Git patches
  against the actual repository baseline where requested.
- Keep README examples in sync with public contracts. Document preconditions,
  emitted data, effects and non-transactional behavior.

## Per-script documentation

Every PowerShell script (.ps1) and reusable module (.psm1), including internal
function fragments and test scripts, must have an adjacent
`README-<ScriptBaseName>.md` (for example,
`README-Get-DotNetProject.md`). Use the exact headings `## Description` and
`## Samples`. Description states responsibility, parameters, pipeline input/output,
side effects and important preconditions. Samples contain actual PowerShell
invocations and explicit example paths. Use read-only examples or WhatIf for
destructive operations. Update the capability index and the individual README
in the same change as the script; do not duplicate implementation code.
