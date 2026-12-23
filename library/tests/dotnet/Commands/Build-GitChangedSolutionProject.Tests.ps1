#requires -Version 7.5
BeforeAll {
    Import-Module (Join-Path $PSScriptRoot '../../../internal/Fragment.psm1')
    Import-Module (Join-Path $PSScriptRoot '../../../dotnet/MaintenancePowerShell.DotNet.psd1')
}

Describe 'Git-changed solution builds' -Tag 'DotNetIntegration' {
    It 'builds only staged solution members once and never invokes the test target' {
        $repo = New-Folder (Join-Path $TestDrive 'repo')
        $null = Invoke-GitCommand $repo @('init','--quiet')
        $targets = '<Project><Target Name="Build"><WriteLinesToFile File="$(MSBuildProjectFullPath).runs" Lines="built"/></Target><Target Name="VSTest"><Error Text="Unexpected test"/></Target></Project>'
        $projects = foreach ($name in 'Changed','Unchanged','Outside') {
            $dir = New-Folder (Join-Path $repo $name)
            New-File (Join-Path $dir "$name.csproj") -Content $targets
        }
        $null = New-File (Join-Path $repo 'Changed/Source.cs')
        $sln = New-File (Join-Path $repo 'App.slnx') -Content '<Solution><Project Path="Changed/Changed.csproj"/><Project Path="Unchanged/Unchanged.csproj"/></Solution>'
        $null = Invoke-GitCommand $repo @('add','--','Changed','Outside')
        $params = @{ Solution = $sln; StagedOnly = $true; NoRestore = $true; NoDependencies = $true }
        @(Build-GitChangedSolutionProject @params -WhatIf).Count | Should -Be 0
        Test-FileSystemPath "$($projects[0]).runs" | Should -BeFalse
        @(Build-GitChangedSolutionProject @params) | Should -Be @($projects[0])
        @(Get-Content -LiteralPath "$($projects[0]).runs") | Should -Be @('built')
        Test-FileSystemPath "$($projects[1]).runs" | Should -BeFalse
        Test-FileSystemPath "$($projects[2]).runs" | Should -BeFalse
        $null = New-File (Join-Path $repo 'Directory.Build.props') -Content '<Project/>'
        $null = Invoke-GitCommand $repo @('add','--','Directory.Build.props')
        @(Build-GitChangedSolutionProject @params) | Should -Be @($projects[0], $projects[1])
        Test-FileSystemPath "$($projects[2]).runs" | Should -BeFalse
    }
}
