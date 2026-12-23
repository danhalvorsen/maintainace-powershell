#requires -Version 7.5
$ErrorActionPreference = 'Stop'
Import-Module (Join-Path $PSScriptRoot '../../internal/Fragment.psm1') -Verbose:$false -ErrorAction Stop

. (Join-Path $PSScriptRoot 'Fragments/Validation/Assert-NpmPackageName.ps1')
. (Join-Path $PSScriptRoot 'Fragments/Package/Get-NpmManifestPath.ps1')
. (Join-Path $PSScriptRoot 'Fragments/Package/Get-NpmDependencyKey.ps1')
. (Join-Path $PSScriptRoot 'Fragments/Package/Invoke-NpmCommand.ps1')
. (Join-Path $PSScriptRoot 'Fragments/Validation/Assert-NpmWorkspaceName.ps1')

Export-ModuleMember -Function Assert-NpmPackageName, Get-NpmManifestPath, Assert-NpmWorkspaceName, Get-NpmDependencyKey, Invoke-NpmCommand
