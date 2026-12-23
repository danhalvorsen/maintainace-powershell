#requires -Version 7.5
[CmdletBinding()]
param(
    [Parameter(Mandatory, Position = 0, ValueFromPipeline)][ValidateNotNullOrEmpty()][string]$Path,
    [ValidateSet('SHA1', 'SHA256', 'SHA384', 'SHA512', 'MD5')][string]$Algorithm = 'SHA256'
)

begin {
    $ErrorActionPreference = 'Stop'
    Import-Module (Join-Path $PSScriptRoot '../../internal/Fragment.psm1') -Verbose:$false -ErrorAction Stop
}

process {
    Fragment\Get-FileContentHash -Path $Path -Algorithm $Algorithm -Verbose:($VerbosePreference -eq 'Continue')
}
