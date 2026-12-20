#requires -Version 7.5
[CmdletBinding()]
param(
    [Parameter(Mandatory, Position = 0, ValueFromPipeline)][string]$Path,
    [Parameter(Mandatory)][ValidateNotNullOrEmpty()][string[]]$Key
)

begin {
    $ErrorActionPreference = 'Stop'
    Import-Module (Join-Path $PSScriptRoot '../../internal/Fragment.psm1') -Verbose:$false -ErrorAction Stop
}

process {
    $document = Read-FragmentJson $Path
    $parent = Find-FragmentJsonParent -Object $document -Key $Key -AllowMissing
    $null -ne $parent -and $parent.Contains($Key[-1])
}
