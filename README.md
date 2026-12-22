# Maintenance PowerShell

Build maintenance workflows from small PowerShell commands that each do one job.
Use them on their own or combine them in a pipeline. For example, the
[npm workflow below](#maintain-npm-projects) creates a package, sets a
dependency, and reads it back as separate steps.

**Today:** Run the scripts from a repository checkout as shown below. PowerShell
7.5+ is required; npm/Node.js and .NET SDK 10 are needed only for operations
that use them. `pnpm run setup` prepares the test dependency, not the library
for terminal use.

**Delivery goal:** Install the library once for your user account, then call
its public commands by name from any directory in a new PowerShell terminal.
No profile edits, repository paths, or manual imports should be necessary.
The installable public module is not yet available.

See [AGENTS.md](AGENTS.md) for authoring and pipeline rules and the [architecture charter](README_maintainace-powershell.md) for the library purpose.

## Initialize a workspace

```powershell
.\Composer.ps1 -ScriptPath .\library\node\New-NpmWorkspace.ps1 -Parameters @{
    Path = 'C:\Users\Dan\repos\my-workspace'
    Name = 'my-workspace'
    Modules = @('schema-abstract', 'catalog-adapter')
} -Logging
```

Without `-Logging`, diagnostics are suppressed (errors are not). Add
`-WhatIf` to preview workspace initialization without writing files.

The workspace contains a root manifest, base TypeScript configuration,
`application/`, and `packages/<module>/`. Each application/module contains
`src/index.ts`, `test/`, `package.json` and `tsconfig.json`. Existing files are
preserved. TypeScript is pinned to 5.9.3 in the root template; no installation
or lockfile creation occurs until requested. The templates use private packages
and NodeNext; configure publishing or another runtime deliberately.

## Maintain npm projects

```powershell
$workspace = 'C:\Users\Dan\repos\my-workspace'

$workspace |
    .\library\node\New-NpmModule.ps1 -Name 'graph-abstract' -PackageName '@my/graph-abstract' |
    .\library\node\Package\Set-NpmDependency.ps1 -Kind Development -Name 'typescript' -Version '5.9.3' |
    .\library\node\Package\Set-NpmScript.ps1 -Name 'check' -Command 'tsc --noEmit' |
    .\library\node\Package\Get-NpmDependency.ps1 -Kind Development

$workspace | .\library\node\Get-NpmWorkspacePackage.ps1
$workspace | .\library\node\Install-NpmDependencies.ps1
```

Manifest changes are deliberately separate from npm installation.

## Filesystem

For Git-aware discovery, import `library/internal/Fragment.psm1` and pipe
[Get-GitChange](library/internal/Fragments/Git/documentation/README-Get-GitChange.md) into
[Resolve-GitProject](library/internal/Fragments/Git/documentation/README-Resolve-GitProject.md)
to list the nearest owning .NET projects and Node packages without building them.

```powershell
'.\packages' | .\library\folders\actions\Get-Folder.ps1 -Pattern '*-adapter'
'.\library\templates\modules\package.json' | .\library\folders\actions\Copy-File.ps1 -Destination '.\package.json'
'.\package.json' | .\library\folders\json\Set-JsonValue.ps1 -Key @('scripts', 'build') -Value 'tsc -p tsconfig.json'
'.\package.json' | .\library\folders\json\Get-JsonValue.ps1 -Key @('scripts', 'build')
'.\package.json' | .\library\folders\json\Test-JsonValue.ps1 -Key @('scripts', 'build')
'.\obsolete' | .\library\folders\actions\Remove-Folder.ps1 -Recurse -WhatIf
```

Copy requires an existing destination parent and preserves an existing file
unless `-Overwrite` is specified. `Insert-File.ps1` composes folder creation
and copy. Recursive removal must be explicit and requires confirmation.
JSON operations target object properties (not array indices or JSONC), use
literal key segments, normalize formatting, and require one writer per file.

## .NET

```powershell
$solution = '.\Platform.slnx' | .\library\dotnet\Solution\New-DotNetSolution.ps1
$library = '.\Identity.Domain' | .\library\dotnet\Projects\New-DotNetLibraryProject.ps1

$solution |
    .\library\dotnet\Solution\Invoke-DotNetSolution.ps1 -Add $library |
    .\library\dotnet\Solution\Invoke-DotNetSolution.ps1 -Query '*Domain*' |
    .\library\dotnet\Projects\Invoke-DotNetProject.ps1 -AddPackage Scrutor |
    .\library\dotnet\Projects\Invoke-DotNetProject.ps1 -Build

'.\Identity.Domain.Tests' |
    .\library\dotnet\Projects\New-DotNetTestProject.ps1 |
    .\library\dotnet\Projects\Invoke-DotNetProject.ps1 -AddReference $library |
    .\library\dotnet\Projects\Invoke-DotNetProject.ps1 -Test
```

Run another existing composition via `Composer.ps1 -ScriptPath <script>
-Parameters @{ ... } -Logging`. Relative project inputs resolve from the caller's
current directory; solution queries return absolute project paths.
Creating a generic project requires a project-producing template supporting
framework, language and no-restore options. Generic creation skips restore unless
`-Restore` is requested. An existing project with the matching filename is
preserved; use maintenance fragments to change it.
The xUnit initializer adds AwesomeAssertions and runs tests on first creation
(use `-SkipTest` to skip execution). A failed workflow may leave partial
state; repair it using the individual maintenance fragments. The initializer
will not overwrite an existing project to repair it.
Package queries default to `--no-restore`; use `-Restore` explicitly.
Build/test and npm install are explicit operations that may access the network.

## Validate

```powershell
# Requires the pinned Pester dependency; initialize with pnpm run setup.
.\Test-Library.ps1
# Optional local .NET CLI integration; no NuGet packages restored.
.\Test-Library.ps1 -IncludeDotNet
```

The test runner parses repository-owned scripts, modules and manifests before running Pester from `library/tests/`. Architecture tests verify discovery, documentation and static script references. Behavioral tests use temporary directories. No tool or test dependency is installed implicitly.

Use `pnpm run setup` to explicitly install the pinned test dependency, then `pnpm test` or `pnpm test:integration` to invoke the same runner.

## Script documentation

Azure Entra ID: [Create an app registration via Bicep](library/azure/entra-id/documentation/README-New-EntraAppRegistration.md).

For an offline Entra External ID example, see the
[example validation guide](library/tests/templates/bicep/azure-entra-id/external-identities/partner-federation/documentation/README-Test-EntraInboundSamlFederationExample.md) and its
[inbound partner SAML federation template](library/templates/bicep/azure-entra-id/external-identities/partner-federation/README.md).

Every script or module under `library/`, including tests and internal helpers,
has its guide in its folder's `documentation/` subfolder. Folder indexes
(`README.md`) stay in place. Outside `library/`, guides stay beside their scripts. Guides are named
`README-<ScriptBaseName>.md` and contain Description and Samples sections.
Run root examples from the repository root and library examples from `library/`
unless a sample specifies another working directory.

### Root

- [Composer.ps1](README-Composer.md)
- [Test-Library.ps1](README-Test-Library.md)
- [concat.ps1](README-concat.md)

### Root compatibility and certificates

- [scripts/concat.ps1](scripts/README-concat.md)
- [Certificate compatibility entry point](certificates/README-New-SelfSignedSigningCertificate.md)
- [Canonical certificate fragment](library/certificates/documentation/README-New-SelfSignedSigningCertificate.md)
- [Setup-Library.ps1](README-Setup-Library.md)

### library/dotnet/Projects

- [Build-DotNetProject.ps1](library/dotnet/Projects/documentation/README-Build-DotNetProject.md)
- [DotNetProject.ps1](library/dotnet/Projects/documentation/README-DotNetProject.md)
- [Get-DotNetProject.ps1](library/dotnet/Projects/documentation/README-Get-DotNetProject.md)
- [Invoke-DotNetProject.ps1](library/dotnet/Projects/documentation/README-Invoke-DotNetProject.md)
- [New-DotNetLibraryProject.ps1](library/dotnet/Projects/documentation/README-New-DotNetLibraryProject.md)
- [New-DotNetProject.ps1](library/dotnet/Projects/documentation/README-New-DotNetProject.md)
- [New-DotNetTestProject.ps1](library/dotnet/Projects/documentation/README-New-DotNetTestProject.md)
- [Test-DotNetProject.ps1](library/dotnet/Projects/documentation/README-Test-DotNetProject.md)
- [Test Git-changed .NET projects](library/dotnet/dotnet-test/run-test-on-projects-that-is-git-changed/documentation/README-Test-GitChangedDotNetProject.md)

### library/dotnet/Projects/Nuget

- [Add-NuGetPackage.ps1](library/dotnet/Projects/Nuget/documentation/README-Add-NuGetPackage.md)
- [Get-DotNetNuGetInventory.ps1](library/dotnet/Projects/Nuget/documentation/README-Get-DotNetNuGetInventory.md)
- [Get-DotNetProjectPackage.ps1](library/dotnet/Projects/Nuget/documentation/README-Get-DotNetProjectPackage.md)
- [Get-NuGetPackage.ps1](library/dotnet/Projects/Nuget/documentation/README-Get-NuGetPackage.md)
- [Remove-NuGetPackage.ps1](library/dotnet/Projects/Nuget/documentation/README-Remove-NuGetPackage.md)

### library/dotnet/Projects/References

- [Add-DotNetProjectReference.ps1](library/dotnet/Projects/References/documentation/README-Add-DotNetProjectReference.md)
- [Get-DotNetProjectReference.ps1](library/dotnet/Projects/References/documentation/README-Get-DotNetProjectReference.md)
- [Remove-DotNetProjectReference.ps1](library/dotnet/Projects/References/documentation/README-Remove-DotNetProjectReference.md)

### library/dotnet/Solution

- [Add-DotNetSolutionProject.ps1](library/dotnet/Solution/documentation/README-Add-DotNetSolutionProject.md)
- [Get-DotNetSolutionProject.ps1](library/dotnet/Solution/documentation/README-Get-DotNetSolutionProject.md)
- [Invoke-DotNetSolution.ps1](library/dotnet/Solution/documentation/README-Invoke-DotNetSolution.md)
- [New-DotNetSolution.ps1](library/dotnet/Solution/documentation/README-New-DotNetSolution.md)
- [Remove-DotNetSolutionProject.ps1](library/dotnet/Solution/documentation/README-Remove-DotNetSolutionProject.md)
- [Refresh solution projects after folder changes](library/dotnet/Solution/documentation/README-Update-DotNetSolutionAfterModificationFolders.md)
- [Extract a SQL Server schema to disk](library/dotnet/Database/documentation/README-Export-SqlDatabaseSchema.md)
- [Export SQL Server schema and data](library/dotnet/Database/documentation/README-Export-SqlDatabaseBacpac.md) and [import a BACPAC](library/dotnet/Database/documentation/README-Import-SqlDatabaseBacpac.md)

### library/folders/actions

- [Copy-File.ps1](library/folders/actions/documentation/README-Copy-File.md)
- [Get-File.ps1](library/folders/actions/documentation/README-Get-File.md)
- [Get-Folder.ps1](library/folders/actions/documentation/README-Get-Folder.md)
- [Insert-File.ps1](library/folders/actions/documentation/README-Insert-File.md)
- [Invoke-SubFolders.ps1](library/folders/actions/documentation/README-Invoke-SubFolders.md)
- [New-File.ps1](library/folders/actions/documentation/README-New-File.md)
- [New-Folder.ps1](library/folders/actions/documentation/README-New-Folder.md)
- [New-FolderWithFiles.ps1](library/folders/actions/documentation/README-New-FolderWithFiles.md)
- [Remove-File.ps1](library/folders/actions/documentation/README-Remove-File.md)
- [Remove-Folder.ps1](library/folders/actions/documentation/README-Remove-Folder.md)
- [Test-FileSystemPath.ps1](library/folders/actions/documentation/README-Test-FileSystemPath.md)

### library/folders/json

- [Get-JsonValue.ps1](library/folders/json/documentation/README-Get-JsonValue.md)
- [New-JsonFile.ps1](library/folders/json/documentation/README-New-JsonFile.md)
- [Read-JsonFile.ps1](library/folders/json/documentation/README-Read-JsonFile.md)
- [Remove-JsonValue.ps1](library/folders/json/documentation/README-Remove-JsonValue.md)
- [Set-JsonValue.ps1](library/folders/json/documentation/README-Set-JsonValue.md)
- [Test-JsonValue.ps1](library/folders/json/documentation/README-Test-JsonValue.md)

### library/internal

- [Fragment.psm1](library/internal/documentation/README-Fragment.md)
- [Azure context validation](library/internal/Fragments/Azure/documentation/README-Assert-AzContext.md)

### library/internal/Fragments/DotNet/Projects

- [Get-Project.ps1](library/internal/Fragments/DotNet/Projects/documentation/README-Get-Project.md)

### library/internal/Fragments/DotNet/Solutions

- [Get-Solution.ps1](library/internal/Fragments/DotNet/Solutions/documentation/README-Get-Solution.md)

### library/internal/Fragments/FileSystem/Paths

- [Get-Path.ps1](library/internal/Fragments/FileSystem/Paths/documentation/README-Get-Path.md)

### library/internal/Fragments/Process

- [Invoke-NativeCommand.ps1](library/internal/Fragments/Process/documentation/README-Invoke-NativeCommand.md)

### library/internal/Fragments/Serialization/Json

- [Find-JsonParent.ps1](library/internal/Fragments/Serialization/Json/documentation/README-Find-JsonParent.md)
- [Read-Json.ps1](library/internal/Fragments/Serialization/Json/documentation/README-Read-Json.md)
- [Write-Json.ps1](library/internal/Fragments/Serialization/Json/documentation/README-Write-Json.md)

### library/internal/Fragments/Serialization/Json/Private

- [Assert-UniqueJsonKeys.ps1](library/internal/Fragments/Serialization/Json/Private/documentation/README-Assert-UniqueJsonKeys.md)

### library/node

- [Get-NpmWorkspacePackage.ps1](library/node/documentation/README-Get-NpmWorkspacePackage.md)
- [Install-NpmDependencies.ps1](library/node/documentation/README-Install-NpmDependencies.md)
- [Invoke-NpmScript.ps1](library/node/documentation/README-Invoke-NpmScript.md)
- [New-NpmModule.ps1](library/node/documentation/README-New-NpmModule.md)
- [New-NpmPackage.ps1](library/node/documentation/README-New-NpmPackage.md)
- [New-NpmProgram.ps1](library/node/documentation/README-New-NpmProgram.md)
- [New-NpmWorkspace.ps1](library/node/documentation/README-New-NpmWorkspace.md)
- [New-Package.ps1](library/node/documentation/README-New-Package.md)

### library/node/Internal

- [Npm.psm1](library/node/Internal/documentation/README-Npm.md)

### library/node/Package

- [Get-NpmDependency.ps1](library/node/Package/documentation/README-Get-NpmDependency.md)
- [Get-NpmPackageName.ps1](library/node/Package/documentation/README-Get-NpmPackageName.md)
- [Get-NpmScript.ps1](library/node/Package/documentation/README-Get-NpmScript.md)
- [New-NpmPackageJson.ps1](library/node/Package/documentation/README-New-NpmPackageJson.md)
- [Remove-NpmDependency.ps1](library/node/Package/documentation/README-Remove-NpmDependency.md)
- [Remove-NpmScript.ps1](library/node/Package/documentation/README-Remove-NpmScript.md)
- [Set-NpmDependency.ps1](library/node/Package/documentation/README-Set-NpmDependency.md)
- [Set-NpmModuleAbstractDependency.ps1](library/node/Package/documentation/README-Set-NpmModuleAbstractDependency.md)
- [Set-NpmPackageName.ps1](library/node/Package/documentation/README-Set-NpmPackageName.md)
- [Set-NpmScript.ps1](library/node/Package/documentation/README-Set-NpmScript.md)

### library/powershell/Modules

- [Get-PowerShellModule.ps1](library/powershell/Modules/documentation/README-Get-PowerShellModule.md)
- [Test-PowerShellModule.ps1](library/powershell/Modules/documentation/README-Test-PowerShellModule.md)
- [Find-PowerShellModule.ps1](library/powershell/Modules/documentation/README-Find-PowerShellModule.md)
- [Install-PowerShellModule.ps1](library/powershell/Modules/documentation/README-Install-PowerShellModule.md)
- [Update-PowerShellModule.ps1](library/powershell/Modules/documentation/README-Update-PowerShellModule.md)
- [Import-PowerShellModule.ps1](library/powershell/Modules/documentation/README-Import-PowerShellModule.md)

### library/concat and templates

- [Get-TreeFile.ps1](library/folders/actions/documentation/README-Get-TreeFile.md)
- [Get-RelativePath.ps1](library/internal/Fragments/FileSystem/Paths/documentation/README-Get-RelativePath.md)
- [Select-ConcatFile.ps1](library/concat/documentation/README-Select-ConcatFile.md)
- [Write-ConcatFile.ps1](library/concat/documentation/README-Write-ConcatFile.md)
- [Get-NpmTemplateProfile.ps1](library/node/Templates/documentation/README-Get-NpmTemplateProfile.md)
- [Assert-NpmPackageName.ps1](library/node/Internal/Fragments/Validation/documentation/README-Assert-NpmPackageName.md)
- [Assert-NpmWorkspaceName.ps1](library/node/Internal/Fragments/Validation/documentation/README-Assert-NpmWorkspaceName.md)
- [Get-NpmManifestPath.ps1](library/node/Internal/Fragments/Package/documentation/README-Get-NpmManifestPath.md)

### library/tests

Tests mirror the source directories they exercise, including internal fragments.
Repository-wide architecture checks and the pinned dependency manifest stay at
the test root. The test runner discovers nested suites recursively.

- [Strict JSON tests](library/tests/folders/json/documentation/README-Json.Tests.md)
- [Entra app registration tests](library/tests/azure/entra-id/documentation/README-EntraAppRegistration.Tests.md)
- [Graph request tests](library/tests/internal/Fragments/Azure/graphApi/documentation/README-GraphRequest.Tests.md)

- [Azure context tests](library/tests/internal/Fragments/Azure/documentation/README-AzureContext.Tests.md)
- [Certificates.Tests.ps1](library/tests/certificates/documentation/README-Certificates.Tests.md)
- [Concat.Tests.ps1](library/tests/concat/documentation/README-Concat.Tests.md)
- [PowerShellModules.Tests.ps1](library/tests/powershell/Modules/documentation/README-PowerShellModules.Tests.md)

- [Architecture.Tests.ps1](library/tests/documentation/README-Architecture.Tests.md)
- [DotNet.Tests.ps1](library/tests/dotnet/Solution/documentation/README-DotNet.Tests.md)
- [FileSystem.Tests.ps1](library/tests/folders/actions/documentation/README-FileSystem.Tests.md)
- [Npm.Tests.ps1](library/tests/node/documentation/README-Npm.Tests.md)
