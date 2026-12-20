#requires -Version 7.5
[CmdletBinding()]
param(
    [Parameter(Mandatory, Position = 0, ValueFromPipeline)][string]$Root,
    [switch]$IncludeRoot
)

begin {
    $ErrorActionPreference = 'Stop'
    Import-Module (Join-Path $PSScriptRoot '../internal/Fragment.psm1') -Verbose:$false -ErrorAction Stop
}

process {
    $folder = Get-FragmentPath $Root -Existing
    $manifest = Join-Path $folder 'package.json'
    if (-not [IO.File]::Exists($manifest)) { throw "Workspace manifest not found: $manifest" }
    $workspace = Read-FragmentJson $manifest
    if ($workspace['workspaces'] -notcontains 'packages/*' -or
        $workspace['workspaces'] -notcontains 'application') {
        throw "Not a supported npm workspace: $folder"
    }
    if ($IncludeRoot) { $manifest }
    $application = Join-Path $folder 'application/package.json'
    if ([IO.File]::Exists($application)) { $application }
    $packages = Join-Path $folder 'packages'
    if ([IO.Directory]::Exists($packages)) {
        & (Join-Path $PSScriptRoot '../folders/actions/Get-Folder.ps1') -Path $packages |
            ForEach-Object {
                $package = Join-Path $_ 'package.json'
                if ([IO.File]::Exists($package)) { $package }
            }
    }
}
