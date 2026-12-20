#requires -Version 7.5
[CmdletBinding(SupportsShouldProcess)]
param(
    [Parameter(Mandatory, Position = 0)][string]$ScriptPath,
    [hashtable]$Parameters = @{},
    [switch]$Logging
)

$ErrorActionPreference = 'Stop'
Import-Module (Join-Path $PSScriptRoot 'library/internal/Fragment.psm1') -Verbose:$false -ErrorAction Stop

$scriptFile = Get-FragmentPath $ScriptPath -Existing
if ([IO.Path]::GetExtension($scriptFile) -ne '.ps1' -or -not [IO.File]::Exists($scriptFile)) {
    throw "Not a PowerShell script: $scriptFile"
}

$command = Get-Command -Name $scriptFile
if (-not $command.Parameters.ContainsKey('Verbose')) {
    throw "The composition must use CmdletBinding: $scriptFile"
}

$arguments = $Parameters.Clone()
$arguments['Verbose'] = [bool]$Logging
if ($WhatIfPreference -or $PSBoundParameters.ContainsKey('WhatIf')) {
    if (-not $command.Parameters.ContainsKey('WhatIf')) {
        throw "The composition does not support WhatIf: $scriptFile"
    }
    $arguments['WhatIf'] = [bool]$WhatIfPreference
}
if ($PSBoundParameters.ContainsKey('Confirm')) {
    if (-not $command.Parameters.ContainsKey('Confirm')) {
        throw "The composition does not support Confirm: $scriptFile"
    }
    $arguments['Confirm'] = [bool]$PSBoundParameters['Confirm']
}
Write-Verbose "Composing: $scriptFile" -Verbose:$Logging
& $scriptFile @arguments
