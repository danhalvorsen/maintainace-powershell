#requires -Version 7.5
BeforeAll {
    $library = Join-Path $PSScriptRoot '../../../..'
    Import-Module (Join-Path $library 'internal/Fragment.psm1')
    $run = Join-Path $library 'dotnet/dotnet-test/run-test-on-projects-that-is-git-changed/Test-GitChangedDotNetProject.ps1'
    $dotnetModule = Join-Path $library 'dotnet/MaintenancePowerShell.DotNet.psd1'
}

Describe 'Testing Git-changed .NET projects' -Tag 'DotNetIntegration' {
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
        ($module.ExportedFunctions.Keys | Sort-Object) | Should -Be @('Test-DotNetProject','Test-GitChangedDotNetProject')
        @(MaintenancePowerShell.DotNet\Test-GitChangedDotNetProject -RepositoryPath $app -StagedOnly -NoRestore) | Should -Be @($project)
        @(Get-Content -LiteralPath $marker) | Should -Be @('tested')
        $location = (Get-Location).Path
        { & $run -RepositoryPath $other -UnstagedOnly -NoRestore } | Should -Throw '*exit code*'
        (Get-Location).Path | Should -Be $location
    }
}
