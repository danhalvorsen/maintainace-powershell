#requires -Version 7.5
[CmdletBinding(SupportsShouldProcess)]
param(
    [Parameter(Mandatory, Position = 0, ValueFromPipeline)][Alias('FolderName')][string]$Path,
    [Parameter(Mandatory)][string[]]$Files,
    [switch]$Overwrite
)

begin {
    $ErrorActionPreference = 'Stop'
    Import-Module (Join-Path $PSScriptRoot '../../internal/Fragment.psm1') -Verbose:$false -ErrorAction Stop
}

process {
    Fragment\Add-FolderFile -Path $Path -Files $Files -Overwrite:$Overwrite -Verbose:($VerbosePreference -eq 'Continue') `
        -WhatIf:$WhatIfPreference -Confirm:($ConfirmPreference -ne 'None' -and $ConfirmPreference -le [System.Management.Automation.ConfirmImpact]::Medium)
}
