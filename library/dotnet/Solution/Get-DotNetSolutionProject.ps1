#requires -Version 7.5
[CmdletBinding()]
param(
    [Parameter(Mandatory, Position = 0, ValueFromPipeline)][string]$Solution,
    [string]$Query = '*'
)

begin {
    $ErrorActionPreference = 'Stop'
    Import-Module (Join-Path $PSScriptRoot '../../internal/Fragment.psm1') -Verbose:$false -ErrorAction Stop
}

process {
    $path = Get-FragmentSolution $Solution
    $directory = [IO.Path]::GetDirectoryName($path)
    $result = Invoke-FragmentCommand -Verbose:($VerbosePreference -eq 'Continue') -Command dotnet -Arguments @('sln', $path, 'list')
    $result | Where-Object { $_ -match '\.[^\\/]*proj$' } |
        ForEach-Object { [IO.Path]::GetFullPath($_.Trim(), $directory) } |
        Where-Object { $_ -like $Query } |
        Sort-Object -CaseSensitive
}
