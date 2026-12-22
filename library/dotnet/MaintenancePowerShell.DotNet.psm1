#requires -Version 7.5
$ErrorActionPreference = 'Stop'
. (Join-Path $PSScriptRoot 'Commands/Test-DotNetProject.ps1')
. (Join-Path $PSScriptRoot 'Commands/Test-GitChangedDotNetProject.ps1')
Export-ModuleMember -Function Test-DotNetProject, Test-GitChangedDotNetProject
