#requires -Version 7.5
[CmdletBinding(SupportsShouldProcess)]
[OutputType([System.Management.Automation.PSModuleInfo])]
param(
    [Parameter(Mandatory, Position = 0, ValueFromPipeline)][string]$Name,
    [Parameter(Mandatory)][version]$Version
)
process {
    $ErrorActionPreference = 'Stop'
    $modules = @(& (Join-Path $PSScriptRoot 'Get-PowerShellModule.ps1') -Name $Name -RequiredVersion $Version)
    if ($modules.Count -eq 0) { throw "Module not available: $Name $Version" }
    if ($PSCmdlet.ShouldProcess("$Name $Version", 'Import module into current session')) {
        Import-Module -FullyQualifiedName @{ ModuleName = $Name; RequiredVersion = $Version } -Global -PassThru -Verbose:$false -ErrorAction Stop
    }
}
