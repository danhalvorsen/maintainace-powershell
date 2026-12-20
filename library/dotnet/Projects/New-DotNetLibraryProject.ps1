#requires -Version 7.5
[CmdletBinding(SupportsShouldProcess)]
param(
    [Parameter(ValueFromPipeline)][string]$Path = (Get-Location).ProviderPath
)

begin {
    $ErrorActionPreference = 'Stop'
}

process {
    if ($PSCmdlet.ShouldProcess($Path, 'Create .NET library')) {
        & (Join-Path $PSScriptRoot 'New-DotNetProject.ps1') -Path $Path -Type classlib -Verbose:($VerbosePreference -eq 'Continue')
    }
}
