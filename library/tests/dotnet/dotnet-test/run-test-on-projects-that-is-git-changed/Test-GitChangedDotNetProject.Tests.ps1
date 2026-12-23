#requires -Version 7.5
BeforeAll {
    $library = Join-Path $PSScriptRoot '../../../..'
    Import-Module (Join-Path $library 'internal/Fragment.psm1')
    $run = Join-Path $library 'dotnet/dotnet-test/runChangedProjects/Test-GitChangedDotNetProject.ps1'
    $dotnetModule = Join-Path $library 'dotnet/MaintenancePowerShell.DotNet.psd1'
}

Describe 'Testing Git-changed .NET projects' -Tag 'DotNetIntegration' {
    It 'runs direct and transitive test consumers once without running libraries or unrelated tests' {
        $repo = New-Folder (Join-Path $TestDrive 'dependency tree')
        $null = Invoke-GitCommand $repo @('init','--quiet')
        $inputProject = New-File (Join-Path $repo 'Core.proj') -Content '<Project/>'
        $null = Invoke-GitCommand $repo @('add','--','Core.proj')
        $null = New-File (Join-Path $repo 'Middle.proj') -Content '<Project><ItemGroup><ProjectReference Include="Core.proj"/></ItemGroup></Project>'
        $testTemplate = '<Project><PropertyGroup><IsTestProject>true</IsTestProject></PropertyGroup><ItemGroup><ProjectReference Include="{0}"/></ItemGroup><Target Name="VSTest"><WriteLinesToFile File="$(MSBuildProjectFullPath).runs" Lines="tested"/></Target></Project>'
        $direct = New-File (Join-Path $repo 'Direct.proj') -Content ($testTemplate -f 'Core.proj')
        $indirect = New-File (Join-Path $repo 'Indirect.proj') -Content ($testTemplate -f 'Middle.proj')
        $unrelated = New-File (Join-Path $repo 'Unrelated.Tests.proj') -Content '<Project><PropertyGroup><IsTestProject>true</IsTestProject></PropertyGroup><Target Name="VSTest"><Error Text="Unrelated test ran"/></Target></Project>'
        $options = @{ RepositoryPath = $repo; DependentTests = $true; StagedOnly = $true; NoRestore = $true; Verbosity = 'minimal' }
        @(& $run @options -WhatIf).Count | Should -Be 0
        Test-FileSystemPath "$direct.runs" | Should -BeFalse
        $results = @(& $run @options)
        $results.Count | Should -Be 2
        $results | Should -Contain $direct
        $results | Should -Contain $indirect
        @(Get-Content -LiteralPath "$indirect.runs") | Should -Be @('tested')
    }

    It 'tests only the staged owner once and never invokes its target during preview' {
        $repo = New-Folder (Join-Path $TestDrive 'work tree')
        $null = Invoke-GitCommand $repo @('init','--quiet')
        @(& $run -RepositoryPath $repo).Count | Should -Be 0
        $app = New-Folder (Join-Path $repo 'app')
        $other = New-Folder (Join-Path $repo 'other')
        $project = New-File (Join-Path $app 'Sample.proj') -Content '<Project><Target Name="VSTest"><WriteLinesToFile File="$(MSBuildProjectDirectory)/runs.txt" Lines="tested"/></Target></Project>'
        $null = New-File (Join-Path $app 'source.cs')
        $null = Invoke-GitCommand $repo @('add','--','app')
        $null = New-File (Join-Path $other 'Other.csproj') -Content '<Project><Target Name="VSTest"><Error Text="Deliberate fixture failure"/></Target></Project>'
        $marker = Join-Path $app 'runs.txt'
        @(& $run -RepositoryPath $app -StagedOnly -WhatIf).Count | Should -Be 0
        Test-FileSystemPath $marker | Should -BeFalse
        $module = Import-Module $dotnetModule -Scope Local -PassThru
        $module.NestedModules.Name | Should -Contain 'Fragment'
        ($module.ExportedFunctions.Keys | Sort-Object) | Should -Be ((Import-PowerShellDataFile $dotnetModule).FunctionsToExport | Sort-Object)
        @(MaintenancePowerShell.DotNet\Test-GitChangedDotNetProject -RepositoryPath $app -StagedOnly -NoRestore) | Should -Be @($project)
        @(Get-Content -LiteralPath $marker) | Should -Be @('tested')
        $location = (Get-Location).Path
        { & $run -RepositoryPath $other -UnstagedOnly -NoRestore } | Should -Throw '*exit code*'
        (Get-Location).Path | Should -Be $location
    }
}
