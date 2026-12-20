#requires -Version 7.5
[CmdletBinding(DefaultParameterSetName = 'Query', SupportsShouldProcess)]
param(
    [Parameter(Mandatory, Position = 0, ValueFromPipeline)][string]$Solution,
    [Parameter(Mandatory, ParameterSetName = 'Add')][string[]]$Add,
    [Parameter(ParameterSetName = 'Add')][string]$SolutionFolder,
    [Parameter(Mandatory, ParameterSetName = 'Remove')][string[]]$Remove,
    [Parameter(ParameterSetName = 'Query')][string]$Query = '*'
)

begin {
    $ErrorActionPreference = 'Stop'
}

process {
    $verbose = $VerbosePreference -eq 'Continue'
    switch ($PSCmdlet.ParameterSetName) {
        'Add' {
            if ($PSCmdlet.ShouldProcess($Solution, 'Add solution projects')) {
                & (Join-Path $PSScriptRoot 'Add-DotNetSolutionProject.ps1') -Solution $Solution -Project $Add -SolutionFolder $SolutionFolder -Verbose:$verbose
            }
        }
        'Remove' {
            if ($PSCmdlet.ShouldProcess($Solution, 'Remove solution projects')) {
                & (Join-Path $PSScriptRoot 'Remove-DotNetSolutionProject.ps1') -Solution $Solution -Project $Remove -Verbose:$verbose
            }
        }
        'Query' {
            & (Join-Path $PSScriptRoot 'Get-DotNetSolutionProject.ps1') -Solution $Solution -Query $Query -Verbose:$verbose
        }
    }
}
