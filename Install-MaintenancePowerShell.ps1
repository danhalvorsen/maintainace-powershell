#requires -Version 7.5
[CmdletBinding(SupportsShouldProcess)]
param(
    [ValidateNotNullOrWhiteSpace()][string]$ModuleRoot = $(if ($IsWindows) {
        Join-Path (Split-Path -Parent $PROFILE.CurrentUserAllHosts) 'Modules'
    } else {
        Join-Path $HOME '.local/share/powershell/Modules'
    })
)

$ErrorActionPreference = 'Stop'
$name = 'MaintenancePowerShell'
$manifest = Import-PowerShellDataFile -LiteralPath (Join-Path $PSScriptRoot "$name.psd1")
$moduleDir = Join-Path ($ExecutionContext.SessionState.Path.GetUnresolvedProviderPathFromPSPath($ModuleRoot)) $name
$destination = Join-Path $moduleDir $manifest.ModuleVersion
if (Test-Path -LiteralPath $destination) { throw "Version $($manifest.ModuleVersion) already exists; refusing to overwrite: $destination" }
if (-not $PSCmdlet.ShouldProcess($destination, 'Install versioned PowerShell module')) { return }

$null = [IO.Directory]::CreateDirectory($moduleDir)
$stage = New-Item -Path $moduleDir -Name ([guid]::NewGuid().ToString('N')) -ItemType Directory
try {
    foreach ($file in $manifest.FileList) {
        $target = Join-Path $stage.FullName $file
        $null = [IO.Directory]::CreateDirectory([IO.Path]::GetDirectoryName($target))
        [IO.File]::Copy((Join-Path $PSScriptRoot $file), $target)
    }
    [IO.Directory]::Move($stage.FullName, $destination)
    $destination
} finally {
    if ($stage.Exists -and [IO.Directory]::Exists($stage.FullName)) {
        [IO.Directory]::Delete($stage.FullName, $true)
    }
}
