# Maintenance PowerShell

Composable filesystem, npm/TypeScript and .NET operations. Requires PowerShell
7.5+; npm/Node.js and .NET SDK 10 are required only for their native operations.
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

Every script or module has an adjacent README named after its basename. Each guide contains a Description and Samples. Root examples assume the repository root as working directory. Guides next to scripts under `library/` use `library/` as their working directory unless stated otherwise.

### Root

- [Composer.ps1](README-Composer.md)
- [Test-Library.ps1](README-Test-Library.md)
- [concat.ps1](README-concat.md)

### Root compatibility and certificates

- [scripts/concat.ps1](scripts/README-concat.md)
- [Certificate compatibility entry point](certificates/README-New-SelfSignedSigningCertificate.md)
- [Canonical certificate fragment](library/certificates/README-New-SelfSignedSigningCertificate.md)
- [Setup-Library.ps1](README-Setup-Library.md)

### library/dotnet/Projects

- [Build-DotNetProject.ps1](library/dotnet/Projects/README-Build-DotNetProject.md)
- [DotNetProject.ps1](library/dotnet/Projects/README-DotNetProject.md)
- [Get-DotNetProject.ps1](library/dotnet/Projects/README-Get-DotNetProject.md)
- [Invoke-DotNetProject.ps1](library/dotnet/Projects/README-Invoke-DotNetProject.md)
- [New-DotNetLibraryProject.ps1](library/dotnet/Projects/README-New-DotNetLibraryProject.md)
- [New-DotNetProject.ps1](library/dotnet/Projects/README-New-DotNetProject.md)
- [New-DotNetTestProject.ps1](library/dotnet/Projects/README-New-DotNetTestProject.md)
- [Test-DotNetProject.ps1](library/dotnet/Projects/README-Test-DotNetProject.md)

### library/dotnet/Projects/Nuget

- [Add-NuGetPackage.ps1](library/dotnet/Projects/Nuget/README-Add-NuGetPackage.md)
- [Get-DotNetNuGetInventory.ps1](library/dotnet/Projects/Nuget/README-Get-DotNetNuGetInventory.md)
- [Get-DotNetProjectPackage.ps1](library/dotnet/Projects/Nuget/README-Get-DotNetProjectPackage.md)
- [Get-NuGetPackage.ps1](library/dotnet/Projects/Nuget/README-Get-NuGetPackage.md)
- [Remove-NuGetPackage.ps1](library/dotnet/Projects/Nuget/README-Remove-NuGetPackage.md)

### library/dotnet/Projects/References

- [Add-DotNetProjectReference.ps1](library/dotnet/Projects/References/README-Add-DotNetProjectReference.md)
- [Get-DotNetProjectReference.ps1](library/dotnet/Projects/References/README-Get-DotNetProjectReference.md)
- [Remove-DotNetProjectReference.ps1](library/dotnet/Projects/References/README-Remove-DotNetProjectReference.md)

### library/dotnet/Solution

- [Add-DotNetSolutionProject.ps1](library/dotnet/Solution/README-Add-DotNetSolutionProject.md)
- [Get-DotNetSolutionProject.ps1](library/dotnet/Solution/README-Get-DotNetSolutionProject.md)
- [Invoke-DotNetSolution.ps1](library/dotnet/Solution/README-Invoke-DotNetSolution.md)
- [New-DotNetSolution.ps1](library/dotnet/Solution/README-New-DotNetSolution.md)
- [Remove-DotNetSolutionProject.ps1](library/dotnet/Solution/README-Remove-DotNetSolutionProject.md)

### library/folders/actions

- [Copy-File.ps1](library/folders/actions/README-Copy-File.md)
- [Get-File.ps1](library/folders/actions/README-Get-File.md)
- [Get-Folder.ps1](library/folders/actions/README-Get-Folder.md)
- [Insert-File.ps1](library/folders/actions/README-Insert-File.md)
- [Invoke-SubFolders.ps1](library/folders/actions/README-Invoke-SubFolders.md)
- [New-File.ps1](library/folders/actions/README-New-File.md)
- [New-Folder.ps1](library/folders/actions/README-New-Folder.md)
- [New-FolderWithFiles.ps1](library/folders/actions/README-New-FolderWithFiles.md)
- [Remove-File.ps1](library/folders/actions/README-Remove-File.md)
- [Remove-Folder.ps1](library/folders/actions/README-Remove-Folder.md)
- [Test-FileSystemPath.ps1](library/folders/actions/README-Test-FileSystemPath.md)

### library/folders/json

- [Get-JsonValue.ps1](library/folders/json/README-Get-JsonValue.md)
- [New-JsonFile.ps1](library/folders/json/README-New-JsonFile.md)
- [Read-JsonFile.ps1](library/folders/json/README-Read-JsonFile.md)
- [Remove-JsonValue.ps1](library/folders/json/README-Remove-JsonValue.md)
- [Set-JsonValue.ps1](library/folders/json/README-Set-JsonValue.md)
- [Test-JsonValue.ps1](library/folders/json/README-Test-JsonValue.md)

### library/internal

- [Fragment.psm1](library/internal/README-Fragment.md)

### library/internal/Fragments/DotNet/Projects

- [Get-FragmentProject.ps1](library/internal/Fragments/DotNet/Projects/README-Get-FragmentProject.md)

### library/internal/Fragments/DotNet/Solutions

- [Get-FragmentSolution.ps1](library/internal/Fragments/DotNet/Solutions/README-Get-FragmentSolution.md)

### library/internal/Fragments/FileSystem/Paths

- [Get-FragmentPath.ps1](library/internal/Fragments/FileSystem/Paths/README-Get-FragmentPath.md)

### library/internal/Fragments/Process

- [Invoke-FragmentCommand.ps1](library/internal/Fragments/Process/README-Invoke-FragmentCommand.md)

### library/internal/Fragments/Serialization/Json

- [Find-FragmentJsonParent.ps1](library/internal/Fragments/Serialization/Json/README-Find-FragmentJsonParent.md)
- [Read-FragmentJson.ps1](library/internal/Fragments/Serialization/Json/README-Read-FragmentJson.md)
- [Write-FragmentJson.ps1](library/internal/Fragments/Serialization/Json/README-Write-FragmentJson.md)

### library/internal/Fragments/Serialization/Json/Private

- [Assert-UniqueJsonKeys.ps1](library/internal/Fragments/Serialization/Json/Private/README-Assert-UniqueJsonKeys.md)

### library/node

- [Get-NpmWorkspacePackage.ps1](library/node/README-Get-NpmWorkspacePackage.md)
- [Install-NpmDependencies.ps1](library/node/README-Install-NpmDependencies.md)
- [Invoke-NpmScript.ps1](library/node/README-Invoke-NpmScript.md)
- [New-NpmModule.ps1](library/node/README-New-NpmModule.md)
- [New-NpmPackage.ps1](library/node/README-New-NpmPackage.md)
- [New-NpmProgram.ps1](library/node/README-New-NpmProgram.md)
- [New-NpmWorkspace.ps1](library/node/README-New-NpmWorkspace.md)
- [New-Package.ps1](library/node/README-New-Package.md)

### library/node/Internal

- [Npm.psm1](library/node/Internal/README-Npm.md)

### library/node/Package

- [Get-NpmDependency.ps1](library/node/Package/README-Get-NpmDependency.md)
- [Get-NpmPackageName.ps1](library/node/Package/README-Get-NpmPackageName.md)
- [Get-NpmScript.ps1](library/node/Package/README-Get-NpmScript.md)
- [New-NpmPackageJson.ps1](library/node/Package/README-New-NpmPackageJson.md)
- [Remove-NpmDependency.ps1](library/node/Package/README-Remove-NpmDependency.md)
- [Remove-NpmScript.ps1](library/node/Package/README-Remove-NpmScript.md)
- [Set-NpmDependency.ps1](library/node/Package/README-Set-NpmDependency.md)
- [Set-NpmModuleAbstractDependency.ps1](library/node/Package/README-Set-NpmModuleAbstractDependency.md)
- [Set-NpmPackageName.ps1](library/node/Package/README-Set-NpmPackageName.md)
- [Set-NpmScript.ps1](library/node/Package/README-Set-NpmScript.md)

### library/powershell/Modules

- [Get-PowerShellModule.ps1](library/powershell/Modules/README-Get-PowerShellModule.md)
- [Test-PowerShellModule.ps1](library/powershell/Modules/README-Test-PowerShellModule.md)
- [Find-PowerShellModule.ps1](library/powershell/Modules/README-Find-PowerShellModule.md)
- [Install-PowerShellModule.ps1](library/powershell/Modules/README-Install-PowerShellModule.md)
- [Update-PowerShellModule.ps1](library/powershell/Modules/README-Update-PowerShellModule.md)
- [Import-PowerShellModule.ps1](library/powershell/Modules/README-Import-PowerShellModule.md)

### library/concat and templates

- [Get-TreeFile.ps1](library/folders/actions/README-Get-TreeFile.md)
- [Get-FragmentRelativePath.ps1](library/internal/Fragments/FileSystem/Paths/README-Get-FragmentRelativePath.md)
- [Select-ConcatFile.ps1](library/concat/README-Select-ConcatFile.md)
- [Write-ConcatFile.ps1](library/concat/README-Write-ConcatFile.md)
- [Get-NpmTemplateProfile.ps1](library/node/Templates/README-Get-NpmTemplateProfile.md)
- [Assert-NpmPackageName.ps1](library/node/Internal/Fragments/Validation/README-Assert-NpmPackageName.md)
- [Assert-NpmWorkspaceName.ps1](library/node/Internal/Fragments/Validation/README-Assert-NpmWorkspaceName.md)
- [Get-NpmManifestPath.ps1](library/node/Internal/Fragments/Package/README-Get-NpmManifestPath.md)

### library/tests

- [Certificates.Tests.ps1](library/tests/README-Certificates.Tests.md)
- [Concat.Tests.ps1](library/tests/README-Concat.Tests.md)
- [PowerShellModules.Tests.ps1](library/tests/README-PowerShellModules.Tests.md)

- [Architecture.Tests.ps1](library/tests/README-Architecture.Tests.md)
- [DotNet.Tests.ps1](library/tests/README-DotNet.Tests.md)
- [FileSystem.Tests.ps1](library/tests/README-FileSystem.Tests.md)
- [Npm.Tests.ps1](library/tests/README-Npm.Tests.md)
