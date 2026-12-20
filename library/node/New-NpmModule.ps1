#requires -Version 7.5
[CmdletBinding(SupportsShouldProcess)]
param(
    [Parameter(Mandatory, Position = 0, ValueFromPipeline)][string]$Root,
    [Parameter(Mandatory)][ValidatePattern('^[a-z0-9][a-z0-9._-]*$')][string]$Name,
    [string]$PackageName,
    [string]$Profile = 'module',
    [ValidatePattern('^\d+\.\d+\.\d+$')][string]$ProfileVersion = '1.0.0'
)

begin {
    $ErrorActionPreference = 'Stop'
    Import-Module (Join-Path $PSScriptRoot '../internal/Fragment.psm1') -Verbose:$false -ErrorAction Stop

    Import-Module (Join-Path $PSScriptRoot 'Internal/Npm.psd1') -DisableNameChecking -Verbose:$false -ErrorAction Stop
    $jsonRoot = Join-Path $PSScriptRoot '../folders/json'
}

process {
    $path = Get-FragmentPath $Root -Existing
    $workspace = & (Join-Path $jsonRoot 'Read-JsonFile.ps1') -Path (Join-Path $path 'package.json')
    if ($workspace['workspaces'] -notcontains 'packages/*') { throw "Not a packages workspace: $path" }
    $effectiveName = if ($PackageName) { $PackageName } else { $Name }
    Assert-NpmPackageName $effectiveName
    $target = Join-Path $path "packages/$Name"
    Assert-NpmWorkspaceName -Root $path -Name $effectiveName -Target $target
    if ($PSCmdlet.ShouldProcess($target, "Initialize npm module $effectiveName")) {
        & (Join-Path $PSScriptRoot 'New-NpmPackage.ps1') -Path $target -Name $effectiveName -Kind Module -Profile $Profile -ProfileVersion $ProfileVersion -Verbose:($VerbosePreference -eq 'Continue')
    }
}
