#requires -Version 7.5
[CmdletBinding()]
param(
    [Parameter(Mandatory, Position = 0, ValueFromPipeline)][ValidateNotNullOrEmpty()][string]$Path,
    [ValidateSet('Any', 'File', 'Folder')][string]$Kind = 'Any'
)

begin {
    $ErrorActionPreference = 'Stop'
    Import-Module (Join-Path $PSScriptRoot '../../internal/Fragment.psm1') -Verbose:$false -ErrorAction Stop
}

process {
    Fragment\Test-FileSystemPath -Path $Path -Kind $Kind -Verbose:($VerbosePreference -eq 'Continue')
}
