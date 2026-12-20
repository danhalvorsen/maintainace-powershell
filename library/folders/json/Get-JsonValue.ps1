#requires -Version 7.5
[CmdletBinding()]
param(
    [Parameter(Mandatory, Position = 0, ValueFromPipeline)][string]$Path,
    [Parameter(Mandatory)][ValidateNotNullOrEmpty()][string[]]$Key,
    [switch]$AllowMissing
)

begin {
    $ErrorActionPreference = 'Stop'
    Import-Module (Join-Path $PSScriptRoot '../../internal/Fragment.psm1') -Verbose:$false -ErrorAction Stop
}

process {
    $document = Read-FragmentJson $Path
    $parent = Find-FragmentJsonParent -Object $document -Key $Key -AllowMissing:$AllowMissing
    if ($null -eq $parent -or -not $parent.Contains($Key[-1])) {
        if (-not $AllowMissing) { throw "Missing JSON property: $($Key[-1])" }
    } else {
        Write-Output -NoEnumerate ($parent[$Key[-1]])
    }
}
