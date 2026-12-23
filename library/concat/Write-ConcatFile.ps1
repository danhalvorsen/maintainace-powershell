#requires -Version 7.5
[CmdletBinding(SupportsShouldProcess)]
param(
    [Parameter(Mandatory)][string]$Root,
    [Parameter(Mandatory)][AllowEmptyCollection()][string[]]$Paths,
    [Parameter(Mandatory)][string]$OutputPath
)

$target = Join-Path $PSScriptRoot 'Output/Write-ConcatFile.ps1'
& $target -Root $Root -Paths $Paths -OutputPath $OutputPath `
    -WhatIf:$WhatIfPreference `
    -Confirm:($ConfirmPreference -ne 'None' -and $ConfirmPreference -le [System.Management.Automation.ConfirmImpact]::Medium) `
    -Verbose:($VerbosePreference -eq 'Continue')
