#requires -Version 7.5
[CmdletBinding(SupportsShouldProcess)]
param(
    [Parameter(Mandatory, Position = 0, ValueFromPipeline)][string]$Path,
    [Parameter(Mandatory, Position = 1)][string]$Destination,
    [switch]$Overwrite
)

begin {
    $ErrorActionPreference = 'Stop'
    Import-Module (Join-Path $PSScriptRoot '../../internal/Fragment.psm1') -Verbose:$false -ErrorAction Stop
}

process {
    $source = Get-FragmentPath $Path -Existing
    $target = Get-FragmentPath $Destination
    if (-not [IO.File]::Exists($source)) { throw "Not a file: $source" }
    if ([IO.Directory]::Exists($target)) { throw "Destination must be a file path: $target" }
    if (-not [IO.Directory]::Exists([IO.Path]::GetDirectoryName($target))) {
        throw "Destination directory does not exist: $target"
    }
    if ([IO.File]::Exists($target) -and -not $Overwrite) {
        Write-Verbose "Preserved: $target"
        $target
    } elseif ($PSCmdlet.ShouldProcess($target, "Copy file from $source")) {
        [IO.File]::Copy($source, $target, [bool]$Overwrite)
        Write-Verbose "Copied: $target"
        $target
    }
}
