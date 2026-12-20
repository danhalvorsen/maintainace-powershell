#requires -Version 7.5
[CmdletBinding(SupportsShouldProcess)]
param(
    [Parameter(Mandatory, Position = 0, ValueFromPipeline)][string]$Solution,
    [Parameter(Mandatory)][ValidateNotNullOrEmpty()][string[]]$Project
)

begin {
    $ErrorActionPreference = 'Stop'
    Import-Module (Join-Path $PSScriptRoot '../../internal/Fragment.psm1') -Verbose:$false -ErrorAction Stop
}

process {
    $path = Get-FragmentSolution $Solution
    $projects = @($Project | ForEach-Object { if ($_ -match '[\\/]' -or $_ -match '\.[^\\/]*proj$') { Get-FragmentPath $_ } else { $_ } })
    $arguments = @('sln', $path, 'remove') + $projects

    if ($PSCmdlet.ShouldProcess($path, 'Remove solution projects')) {
        Invoke-FragmentCommand -Verbose:($VerbosePreference -eq 'Continue') -Command dotnet -Arguments $arguments | ForEach-Object { Write-Verbose $_ }
        $path
    }
}
