#requires -Version 7.5
[CmdletBinding(SupportsShouldProcess)]
param(
    [Parameter(Mandatory, Position = 0, ValueFromPipeline)][string]$Project,
    [switch]$NoRestore,
    [switch]$NoDependencies
)

begin {
    $ErrorActionPreference = 'Stop'
    Import-Module (Join-Path $PSScriptRoot '../../internal/Fragment.psm1') -Verbose:$false -ErrorAction Stop
}

process {
    $path = Get-Project $Project -AllowExplicitProj
    $arguments = @('build', $path)
    if ($NoRestore) { $arguments += '--no-restore' }
    if ($NoDependencies) { $arguments += '--no-dependencies' }
    if ($PSCmdlet.ShouldProcess($path, 'Build .NET project')) {
        Invoke-NativeCommand -Verbose:($VerbosePreference -eq 'Continue') -Command dotnet -Arguments $arguments | ForEach-Object { Write-Verbose $_ }
        $path
    }
}
