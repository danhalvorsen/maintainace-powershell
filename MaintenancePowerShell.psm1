#requires -Version 7.5
$ErrorActionPreference = 'Stop'
$manifest = Import-PowerShellDataFile -LiteralPath (Join-Path $PSScriptRoot 'MaintenancePowerShell.psd1')

# Alias the executable scripts themselves so their parameter binding, pipeline
# lifecycle and $PSScriptRoot are identical to direct script invocation.
foreach ($file in $manifest.FileList) {
    if ([IO.Path]::GetExtension($file) -ne '.ps1' -or ($file -split '[\\/]') -contains 'internal') { continue }
    $name = if ($file -eq 'Composer.ps1') { 'Invoke-MaintenanceComposition' } else { [IO.Path]::GetFileNameWithoutExtension($file) }
    if ($name -notin $manifest.AliasesToExport) { continue }
    $scriptFile = Get-Item -LiteralPath (Join-Path $PSScriptRoot $file) -ErrorAction Stop
    Set-Alias -Name $name -Value $scriptFile.FullName -Scope Script
}
Export-ModuleMember -Alias $manifest.AliasesToExport
