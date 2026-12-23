#requires -Version 7.5
BeforeAll {
    $root = (Resolve-Path -LiteralPath (Join-Path $PSScriptRoot '../../..')).ProviderPath
    Import-Module (Join-Path $root 'internal/Fragment.psm1')
    $solutionScripts = Join-Path $root 'dotnet/Solution'
    $projectScripts = Join-Path $root 'dotnet/Projects'
}

Describe 'Solution and project composition' -Tag 'DotNetIntegration' {
    It 'repairs a moved project and incoming reference without changing placement or unrelated text' -ForEach @(
        @{ Extension = 'sln' }, @{ Extension = 'slnx' }
    ) {
        $folder = Join-Path $TestDrive "relocate-$Extension"
        $dep = Join-Path $folder 'Dependency' | & (Join-Path $projectScripts 'New-DotNetLibraryProject.ps1')
        $app = Join-Path $folder 'App' | & (Join-Path $projectScripts 'New-DotNetLibraryProject.ps1')
        $solution = Join-Path $folder "App.$Extension" | & (Join-Path $solutionScripts 'New-DotNetSolution.ps1')
        $null = & (Join-Path $solutionScripts 'Add-DotNetSolutionProject.ps1') $solution -Project $app,$dep -SolutionFolder 'Group/Nested'
        $null = dotnet add $app reference $dep
        $LASTEXITCODE | Should -Be 0
        $original = [IO.File]::ReadAllText($solution)
        $appHash = (Get-FileHash -LiteralPath $app).Hash
        $new = (New-Item -ItemType Directory -Path (Join-Path $folder 'Libraries')).FullName
        Move-Item -LiteralPath (Split-Path $dep) -Destination $new
        $update = Join-Path $solutionScripts 'Update-DotNetSolutionAfterModificationFolders.ps1'
        $null = & $update $solution -ModifiedFolder $new -WhatIf
        [IO.File]::ReadAllText($solution) | Should -BeExactly $original
        (Get-FileHash -LiteralPath $app).Hash | Should -Be $appHash
        $duplicate = Join-Path $new 'Dependency.csproj'
        Copy-Item -LiteralPath (Join-Path $new 'Dependency/Dependency.csproj') -Destination $duplicate
        { & $update $solution -ModifiedFolder $new } | Should -Throw '*Ambiguous*'
        [IO.File]::ReadAllText($solution) | Should -BeExactly $original
        (Get-FileHash -LiteralPath $app).Hash | Should -Be $appHash
        Remove-Item -LiteralPath $duplicate
        & $update $solution -ModifiedFolder $new | Should -Be $solution
        $separator = if ($Extension -eq 'sln') { '\' } else { '/' }
        $relative = "Dependency${separator}Dependency.csproj"
        [IO.File]::ReadAllText($solution) | Should -BeExactly ($original.Replace($relative,"Libraries${separator}$relative"))
        ([xml](Get-Content $app -Raw)).SelectSingleNode('//ProjectReference').Include.Replace('\','/') | Should -Be '../Libraries/Dependency/Dependency.csproj'
        $hashes = @(Get-FileHash -LiteralPath $solution,$app).Hash
        & $update $solution -ModifiedFolder $folder -RepairOnly | Should -Be $solution
        @(Get-FileHash -LiteralPath $solution,$app).Hash | Should -Be $hashes
        dotnet build $solution --nologo | Out-Null
        $LASTEXITCODE | Should -Be 0
    }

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
        $xml = [xml](Get-Content -Raw -LiteralPath (Set-PathExtension $solution '.slnx'))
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
