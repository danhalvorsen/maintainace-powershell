#requires -Version 7.5
[CmdletBinding(SupportsShouldProcess)]
param(
    [Parameter(Mandatory, Position = 0, ValueFromPipeline)][string]$Solution,
    [Parameter(Mandatory)][ValidateNotNullOrEmpty()][string[]]$Project,
    [string]$SolutionFolder
)

begin {
    $ErrorActionPreference = 'Stop'
    Import-Module (Join-Path $PSScriptRoot '../../internal/Fragment.psm1') -Verbose:$false -ErrorAction Stop
}

process {
    $path = Get-FragmentSolution $Solution
    $projects = @($Project | ForEach-Object { Get-FragmentProject $_ })
    $arguments = @('sln', $path, 'add') + $projects
    if ($SolutionFolder) { $arguments += @('--solution-folder', $SolutionFolder) }
    if ($PSCmdlet.ShouldProcess($path, 'Add solution projects')) {
        Invoke-FragmentCommand -Verbose:($VerbosePreference -eq 'Continue') -Command dotnet -Arguments $arguments | ForEach-Object { Write-Verbose $_ }
        $path
    }
}
