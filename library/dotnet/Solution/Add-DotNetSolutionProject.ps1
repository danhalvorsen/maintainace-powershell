#requires -Version 7.5
[CmdletBinding(SupportsShouldProcess, DefaultParameterSetName = 'Folder')]
param(
    [Parameter(Mandatory, Position = 0, ValueFromPipeline)][string]$Solution,
    [Parameter(Mandatory)][ValidateNotNullOrEmpty()][string[]]$Project,
    [Parameter(ParameterSetName = 'Folder')][string]$SolutionFolder,
    [Parameter(ParameterSetName = 'Root')][switch]$InRoot,
    [switch]$NoReferences
)

begin {
    $ErrorActionPreference = 'Stop'
    Import-Module (Join-Path $PSScriptRoot '../../internal/Fragment.psm1') -Verbose:$false -ErrorAction Stop
}

process {
    $path = Get-Solution $Solution
    $projects = @($Project | ForEach-Object { Get-Project $_ })
    $arguments = @('sln', $path, 'add') + $projects
    if ($SolutionFolder) { $arguments += @('--solution-folder', $SolutionFolder) }
    if ($InRoot) { $arguments += '--in-root' }
    if ($NoReferences) { $arguments += @('--include-references', 'false') }
    if ($PSCmdlet.ShouldProcess($path, 'Add solution projects')) {
        Invoke-NativeCommand -Verbose:($VerbosePreference -eq 'Continue') -Command dotnet -Arguments $arguments | ForEach-Object { Write-Verbose $_ }
        $path
    }
}
