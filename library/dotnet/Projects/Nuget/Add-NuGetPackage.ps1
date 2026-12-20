#requires -Version 7.5
[CmdletBinding(SupportsShouldProcess)]
param(
    [Parameter(Mandatory, Position = 0)][ValidateNotNullOrEmpty()][string]$PackageName,
    [Parameter(Position = 1)][string]$Version,
    [Parameter(ValueFromPipeline)][string]$Project = (Get-Location).ProviderPath,
    [switch]$NoRestore
)

begin {
    $ErrorActionPreference = 'Stop'
    Import-Module (Join-Path $PSScriptRoot '../../../internal/Fragment.psm1') -Verbose:$false -ErrorAction Stop
}

process {
    $path = Get-FragmentProject $Project
    $arguments = @('package', 'add', $PackageName, '--project', $path)
    if ($Version) { $arguments += @('--version', $Version) }
    if ($NoRestore) { $arguments += '--no-restore' }
    if ($PSCmdlet.ShouldProcess($path, "Add NuGet package $PackageName")) {
        Invoke-FragmentCommand -Verbose:($VerbosePreference -eq 'Continue') -Command dotnet -Arguments $arguments | ForEach-Object { Write-Verbose $_ }
        $path
    }
}
