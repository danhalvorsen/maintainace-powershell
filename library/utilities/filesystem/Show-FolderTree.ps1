#requires -Version 7.5
[CmdletBinding()]
[OutputType([string])]
param(
    [Parameter(Position = 0, ValueFromPipeline)][string]$Path = '.',
    [switch]$IncludeFiles,
    [switch]$Ascii
)

begin {
    $ErrorActionPreference = 'Stop'
    Import-Module (Join-Path $PSScriptRoot '../../internal/Fragment.psm1') -Verbose:$false -ErrorAction Stop
}

process {
    $root = Get-Path $Path -Existing
    if (-not (Test-FileSystemPath $root -Kind Folder)) {
        throw "Folder not found: $root"
    }

    $arguments = @($root)
    if ($IncludeFiles) { $arguments += '/F' }
    if ($Ascii) { $arguments += '/A' }

    Invoke-NativeCommand -Command tree -Arguments $arguments
}
