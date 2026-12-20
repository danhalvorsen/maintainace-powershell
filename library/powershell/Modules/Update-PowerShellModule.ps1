#requires -Version 7.5
[CmdletBinding(SupportsShouldProcess)]
[OutputType([System.Management.Automation.PSModuleInfo])]
param(
    [Parameter(Mandatory, Position = 0, ValueFromPipeline)][string]$Name,
    [Parameter(Mandatory)][version]$Version,
    [Parameter(Mandatory)][ValidateNotNullOrEmpty()][string]$Repository,
    [ValidateSet('CurrentUser', 'AllUsers')][string]$Scope = 'CurrentUser'
)
process {
    $ErrorActionPreference = 'Stop'
    $installed = @(& (Join-Path $PSScriptRoot 'Get-PowerShellModule.ps1') -Name $Name)
    if ($installed.Count -eq 0) { throw "Module not installed: $Name" }
    if ($installed[0].Version -gt $Version) { throw "Refusing to downgrade $Name from $($installed[0].Version) to $Version" }
    if ($installed[0].Version -eq $Version) { $installed[0] }
    elseif ($PSCmdlet.ShouldProcess("$Name $($installed[0].Version) -> $Version", 'Install newer module version side-by-side')) {
        & (Join-Path $PSScriptRoot 'Install-PowerShellModule.ps1') -Name $Name -Version $Version -Repository $Repository -Scope $Scope -Confirm:$false
    }
}
