#requires -Version 7.5
[CmdletBinding(SupportsShouldProcess)]
param(
    [Parameter(Mandatory, Position = 0, ValueFromPipeline)][string]$Project,
    [switch]$NoRestore,
    [ValidateSet('quiet', 'minimal', 'normal', 'detailed', 'diagnostic')][string]$Verbosity
)

begin {
    $ErrorActionPreference = 'Stop'
    Import-Module (Join-Path $PSScriptRoot '../MaintenancePowerShell.DotNet.psd1') -Scope Local -Verbose:$false -ErrorAction Stop
}

process {
    $params = @{
        Project = $Project
        NoRestore = $NoRestore
        WhatIf = $WhatIfPreference
        Verbose = ($VerbosePreference -eq 'Continue')
        Confirm = ($ConfirmPreference -ne 'None' -and $ConfirmPreference -le [System.Management.Automation.ConfirmImpact]::Medium)
    }
    if ($PSBoundParameters.ContainsKey('Verbosity')) { $params.Verbosity = $Verbosity }
    MaintenancePowerShell.DotNet\Test-DotNetProject @params
}
