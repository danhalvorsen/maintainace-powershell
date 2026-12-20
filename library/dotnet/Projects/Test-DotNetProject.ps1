#requires -Version 7.5
[CmdletBinding(SupportsShouldProcess)]
param(
    [Parameter(Mandatory, Position = 0, ValueFromPipeline)][string]$Project,
    [switch]$NoRestore
)

begin {
    $ErrorActionPreference = 'Stop'
    Import-Module (Join-Path $PSScriptRoot '../../internal/Fragment.psm1') -Verbose:$false -ErrorAction Stop
}

process {
    $path = Get-FragmentProject $Project
    $arguments = @('test', $path)
    if ($NoRestore) { $arguments += '--no-restore' }
    if ($PSCmdlet.ShouldProcess($path, 'Test .NET project')) {
        Invoke-FragmentCommand -Verbose:($VerbosePreference -eq 'Continue') -Command dotnet -Arguments $arguments | ForEach-Object { Write-Verbose $_ }
        $path
    }
}
