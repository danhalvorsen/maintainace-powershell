#requires -Version 7.5
[CmdletBinding()]
param(
    [Parameter(Mandatory, Position = 0, ValueFromPipeline)][ValidateNotNullOrEmpty()][string]$Path,
    [string]$Pattern = '*',
    [switch]$Recurse
)

begin {
    $ErrorActionPreference = 'Stop'
    Import-Module (Join-Path $PSScriptRoot '../../internal/Fragment.psm1') -Verbose:$false -ErrorAction Stop
}

process {
    Fragment\Get-Folder -Path $Path -Pattern $Pattern -Recurse:$Recurse -Verbose:($VerbosePreference -eq 'Continue')
}
