#requires -Version 7.5
[CmdletBinding()]
[OutputType([string])]
param(
    [Parameter(Mandatory, Position = 0, ValueFromPipeline)][string]$Root,
    [Alias('DirectoryFilter')]
    [string[]]$ExcludeDirectories = @(),
    [string[]]$ExcludeDirectoryContaining = @()
)
begin {
    $ErrorActionPreference = 'Stop'
    Import-Module (Join-Path $PSScriptRoot '../../internal/Fragment.psm1') -Verbose:$false -ErrorAction Stop
}
process {
    Fragment\Get-TreeFile -Root $Root -ExcludeDirectories $ExcludeDirectories -ExcludeDirectoryContaining $ExcludeDirectoryContaining -Verbose:($VerbosePreference -eq 'Continue')
}
