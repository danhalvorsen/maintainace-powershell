#requires -Version 7.5
[CmdletBinding(SupportsShouldProcess)]
param()

$ErrorActionPreference = 'Stop'
$dependency = Import-PowerShellDataFile -LiteralPath (Join-Path $PSScriptRoot 'library/tests/dependencies.psd1')
$cache = Join-Path ([Environment]::GetFolderPath('LocalApplicationData')) $dependency.LocalModuleCache
$manifest = Join-Path $cache $dependency.Name $dependency.Version "$($dependency.Name).psd1"
$redirected = $IsWindows -and [Environment]::GetFolderPath('MyDocuments').StartsWith('\\')
if ((Test-Path -LiteralPath $manifest -PathType Leaf) -or $redirected) {
    if (-not (Test-Path -LiteralPath $manifest -PathType Leaf)) {
        if (-not $PSCmdlet.ShouldProcess($cache, "Save $($dependency.Name) $($dependency.Version) from $($dependency.Repository)")) { return }
        $null = [IO.Directory]::CreateDirectory($cache)
        Save-PSResource -Name $dependency.Name -Version "[$($dependency.Version)]" -Repository $dependency.Repository -Path $cache -ErrorAction Stop
    }
    if (-not $WhatIfPreference) {
        Import-Module -Name $manifest -RequiredVersion $dependency.Version -PassThru -ErrorAction Stop
    }
    return
}
$arguments = @{
    Name = $dependency.Name
    Version = [version]$dependency.Version
    Repository = $dependency.Repository
    Scope = 'CurrentUser'
    WhatIf = $WhatIfPreference
    Verbose = ($VerbosePreference -eq 'Continue')
}
if ($PSBoundParameters.ContainsKey('Confirm')) { $arguments.Confirm = $PSBoundParameters.Confirm }
$installed = & (Join-Path $PSScriptRoot 'library/powershell/Modules/Install-PowerShellModule.ps1') @arguments
if ($installed -and -not $WhatIfPreference) {
    Import-Module -Name $dependency.Name -RequiredVersion $dependency.Version -PassThru -ErrorAction Stop
}
