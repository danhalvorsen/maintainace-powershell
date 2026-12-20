#requires -Version 7.5
BeforeAll {
    $root = Split-Path -Parent $PSScriptRoot
    $solutionScripts = Join-Path $root 'dotnet/Solution'
    $projectScripts = Join-Path $root 'dotnet/Projects'
}

Describe 'Solution and project composition' -Tag 'DotNetIntegration' {
    It 'creates, adds, queries and removes project membership without deleting the project' -ForEach @(
        @{ Extension = 'sln' },
        @{ Extension = 'slnx' }
    ) {
        $folder = Join-Path $TestDrive $Extension
        $library = Join-Path $folder 'My.Library' | & (Join-Path $projectScripts 'New-DotNetLibraryProject.ps1')
        $solution = Join-Path $folder "Graph.$Extension" | & (Join-Path $solutionScripts 'New-DotNetSolution.ps1')
        $solution |
            & (Join-Path $solutionScripts 'Invoke-DotNetSolution.ps1') -Add $library |
            & (Join-Path $solutionScripts 'Invoke-DotNetSolution.ps1') -Query '*Library*' |
            Should -Be $library
        $solution | & (Join-Path $solutionScripts 'Invoke-DotNetSolution.ps1') -Remove $library | Should -Be $solution
        @($solution | & (Join-Path $solutionScripts 'Get-DotNetSolutionProject.ps1')).Count | Should -Be 0
        Test-Path -LiteralPath $library | Should -BeTrue
    }
}
