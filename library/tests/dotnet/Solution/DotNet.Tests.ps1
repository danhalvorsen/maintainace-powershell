#requires -Version 7.5
BeforeAll {
    $root = (Resolve-Path -LiteralPath (Join-Path $PSScriptRoot '../../..')).ProviderPath
    $solutionScripts = Join-Path $root 'dotnet/Solution'
    $projectScripts = Join-Path $root 'dotnet/Projects'
}

Describe 'Solution and project composition' -Tag 'DotNetIntegration' {
    It 'refreshes selected members while preserving placement and skipping unrelated missing members' -ForEach @(
        @{ Extension = 'sln' },
        @{ Extension = 'slnx' }
    ) {
        $folder = Join-Path $TestDrive "refresh-$Extension"
        $api = Join-Path $folder 'Api' | & (Join-Path $projectScripts 'New-DotNetLibraryProject.ps1')
        $other = Join-Path $folder 'ApiExtra' | & (Join-Path $projectScripts 'New-DotNetLibraryProject.ps1')
        $solution = Join-Path $folder "App.$Extension" | & (Join-Path $solutionScripts 'New-DotNetSolution.ps1')
        $add = Join-Path $solutionScripts 'Add-DotNetSolutionProject.ps1'
        $refresh = Join-Path $solutionScripts 'Update-DotNetSolutionAfterModificationFolders.ps1'
        $null = & $add $solution -Project $api -SolutionFolder 'Services/Nested'
        $null = & $add $solution -Project $other -InRoot
        Remove-Item -LiteralPath $other
        $changed = (New-Item -ItemType Directory -Path (Join-Path $folder 'Api/Controllers')).FullName
        $hash = (Get-FileHash -LiteralPath $solution).Hash
        $solution | & $refresh -ModifiedFolder $changed -WhatIf | Should -BeNullOrEmpty
        (Get-FileHash -LiteralPath $solution).Hash | Should -Be $hash
        { $solution | & $refresh -ModifiedFolder $folder } | Should -Throw
        (Get-FileHash -LiteralPath $solution).Hash | Should -Be $hash
        @($solution | & $refresh -ModifiedFolder $changed,(Split-Path $api)) | Should -Be @($solution)
        if ($Extension -eq 'sln') {
            dotnet sln $solution migrate | Out-Null
            $LASTEXITCODE | Should -Be 0
        }
        $xml = [xml](Get-Content -Raw -LiteralPath ([IO.Path]::ChangeExtension($solution, '.slnx')))
        $xml.SelectSingleNode('/Solution/Folder[@Name="/Services/Nested/"]/Project').Path | Should -Be 'Api/Api.csproj'
        $xml.Solution.Project.Path | Should -Be 'ApiExtra/ApiExtra.csproj'
    }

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
