#requires -Version 7.5
[CmdletBinding()]
param(
    [Parameter(Mandatory, Position = 0, ValueFromPipeline)][string]$Project
)

begin {
    $ErrorActionPreference = 'Stop'
    Import-Module (Join-Path $PSScriptRoot '../../../internal/Fragment.psm1') -Verbose:$false -ErrorAction Stop
}

process {
    $path = Get-FragmentProject $Project
    $directory = [IO.Path]::GetDirectoryName($path)
    $result = Invoke-FragmentCommand -Verbose:($VerbosePreference -eq 'Continue') -Command dotnet -Arguments @('reference', 'list', '--project', $path)
    $result | Where-Object { $_ -match '\.[^\\/]*proj$' } |
        ForEach-Object { [IO.Path]::GetFullPath($_.Trim(), $directory) }
}
