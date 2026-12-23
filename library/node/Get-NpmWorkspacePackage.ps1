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
    $folder = Get-Path $Root -Existing
    $manifest = Join-Path $folder 'package.json'
    if (-not (Test-FileSystemPath $manifest -Kind File)) { throw "Workspace manifest not found: $manifest" }
    $workspace = Read-Json $manifest
    if ($workspace['workspaces'] -notcontains 'packages/*' -or
        $workspace['workspaces'] -notcontains 'application') {
        throw "Not a supported npm workspace: $folder"
    }
    if ($IncludeRoot) { $manifest }
    $application = Join-Path $folder 'application/package.json'
    if (Test-FileSystemPath $application -Kind File) { $application }
    $packages = Join-Path $folder 'packages'
    if (Test-FileSystemPath $packages -Kind Folder) {
        & (Join-Path $PSScriptRoot '../folders/actions/Get-Folder.ps1') -Path $packages |
            ForEach-Object {
                $package = Join-Path $_ 'package.json'
                if (Test-FileSystemPath $package -Kind File) { $package }
            }
    }
}
