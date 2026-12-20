#requires -Version 7.5
[CmdletBinding()]
[OutputType([bool])]
param(
    [Parameter(Mandatory, Position = 0, ValueFromPipeline)][string]$Name,
    [version]$RequiredVersion
)
process {
    $parameters = @{ Name = $Name }
    if ($null -ne $RequiredVersion) { $parameters.RequiredVersion = $RequiredVersion }
    @(& (Join-Path $PSScriptRoot 'Get-PowerShellModule.ps1') @parameters).Count -gt 0
}
