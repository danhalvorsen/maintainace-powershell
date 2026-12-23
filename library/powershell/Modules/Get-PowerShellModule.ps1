#requires -Version 7.5
[CmdletBinding()]
[OutputType([System.Management.Automation.PSModuleInfo])]
param(
    [Parameter(Mandatory, Position = 0, ValueFromPipeline)][ValidatePattern('^[a-zA-Z0-9][a-zA-Z0-9._-]*$')][string]$Name,
    [version]$RequiredVersion
)
process {
    Import-Module (Join-Path $PSScriptRoot '../../internal/Fragment.psm1') -Verbose:$false -ErrorAction Stop
    Get-AvailablePowerShellModule -Name $Name |
        Where-Object { $_.Name -eq $Name -and ($null -eq $RequiredVersion -or $_.Version -eq $RequiredVersion) } |
        Sort-Object -Property @{ Expression = 'Version'; Descending = $true }, Path
}
