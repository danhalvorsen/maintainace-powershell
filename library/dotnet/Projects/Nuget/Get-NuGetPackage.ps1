#requires -Version 7.5
[CmdletBinding()]
param(
    [Parameter(Mandatory, Position = 0, ValueFromPipeline)][string]$Project,
    [switch]$IncludeTransitive,
    [switch]$Restore
)

begin {
    $ErrorActionPreference = 'Stop'
    Import-Module (Join-Path $PSScriptRoot '../../../internal/Fragment.psm1') -Verbose:$false -ErrorAction Stop
}

process {
    $path = Get-FragmentProject $Project
    $arguments = @('package', 'list', '--project', $path, '--format', 'json', '--output-version', '1')
    if ($IncludeTransitive) { $arguments += '--include-transitive' }
    if (-not $Restore) { $arguments += '--no-restore' }
    $result = Invoke-FragmentCommand -Verbose:($VerbosePreference -eq 'Continue') -Command dotnet -Arguments $arguments
    $result -join "`n" | ConvertFrom-Json -DateKind String
}
