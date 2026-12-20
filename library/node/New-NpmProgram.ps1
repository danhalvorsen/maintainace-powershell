#requires -Version 7.5
[CmdletBinding(SupportsShouldProcess)]
param(
    [Parameter(Mandatory, Position = 0, ValueFromPipeline)][string]$Root,
    [string]$Name = 'application'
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
    if ($workspace['workspaces'] -notcontains 'application') { throw "Not an application workspace: $path" }
    $target = Join-Path $path 'application'
    Assert-NpmWorkspaceName -Root $path -Name $Name -Target $target
    if ($PSCmdlet.ShouldProcess($target, "Initialize npm application $Name")) {
        & (Join-Path $PSScriptRoot 'New-NpmPackage.ps1') -Path $target -Name $Name -Kind Program -Verbose:($VerbosePreference -eq 'Continue')
    }
}
