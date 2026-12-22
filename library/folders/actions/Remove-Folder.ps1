#requires -Version 7.5
[CmdletBinding(SupportsShouldProcess, ConfirmImpact = 'High')]
param(
    [Parameter(Mandatory, Position = 0, ValueFromPipeline)][ValidateNotNullOrEmpty()][string]$Path,
    [switch]$Recurse
)

begin {
    $ErrorActionPreference = 'Stop'
    Import-Module (Join-Path $PSScriptRoot '../../internal/Fragment.psm1') -Verbose:$false -ErrorAction Stop
}

process {
    Fragment\Remove-Folder -Path $Path -Recurse:$Recurse -Verbose:($VerbosePreference -eq 'Continue') `
        -WhatIf:$WhatIfPreference -Confirm:($ConfirmPreference -ne 'None' -and $ConfirmPreference -le [System.Management.Automation.ConfirmImpact]::High)
}
