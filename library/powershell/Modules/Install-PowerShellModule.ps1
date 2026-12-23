#requires -Version 7.5
[CmdletBinding(SupportsShouldProcess)]
[OutputType([System.Management.Automation.PSModuleInfo])]
param(
    [Parameter(Mandatory, Position = 0, ValueFromPipeline)][ValidatePattern('^[a-zA-Z0-9][a-zA-Z0-9._-]*$')][string]$Name,
    [Parameter(Mandatory)][version]$Version,
    [Parameter(Mandatory)][ValidateNotNullOrEmpty()][string]$Repository,
    [ValidateSet('CurrentUser', 'AllUsers')][string]$Scope = 'CurrentUser'
)
process {
    $ErrorActionPreference = 'Stop'
    Import-Module (Join-Path $PSScriptRoot '../../internal/Fragment.psm1') -Verbose:$false -ErrorAction Stop
    $get = Join-Path $PSScriptRoot 'Get-PowerShellModule.ps1'
    $existing = @(& $get -Name $Name -RequiredVersion $Version)
    if ($existing.Count -gt 0) {
        Write-Verbose "$Name $Version is already available."
        $existing[0]
    } elseif ($PSCmdlet.ShouldProcess("$Name $Version ($Repository, $Scope)", 'Install PowerShell module')) {
        $resource = @(& (Join-Path $PSScriptRoot 'Find-PowerShellModule.ps1') -Name $Name -Version $Version -Repository $Repository)
        if ($resource.Count -ne 1 -or $resource[0].Name -ne $Name -or [version]$resource[0].Version -ne $Version) {
            throw "Expected exactly one matching module: $Name $Version in $Repository"
        }
        # Keep repository trust and license prompts; do not change user settings.
        $null = Install-PowerShellResourceModule -Resource $resource[0] -Scope $Scope -Repository $Repository
        $installed = @(& $get -Name $Name -RequiredVersion $Version)
        if ($installed.Count -eq 0) { throw "Installed module is not discoverable: $Name $Version" }
        $installed[0]
    }
}
