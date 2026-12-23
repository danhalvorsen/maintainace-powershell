#requires -Version 7.5
BeforeAll {
    $originalModulePath = $env:PSModulePath
    $libraryRoot = (Resolve-Path -LiteralPath (Join-Path $PSScriptRoot '../../..')).ProviderPath
    Import-Module (Join-Path $libraryRoot 'internal/Fragment.psm1')
    $modules = Join-Path $libraryRoot 'powershell/Modules'
    $fixtureRoot = Join-Path $TestDrive 'module path'
    $moduleName = 'MaintenanceFixture.' + [guid]::NewGuid().ToString('N')
    $fixtureDirectory = Join-Path $fixtureRoot "$moduleName/1.2.0"
    $null = New-Item -ItemType Directory -Path $fixtureDirectory -Force
    $moduleFile = Join-Path $fixtureDirectory "$moduleName.psm1"
    [IO.File]::WriteAllText($moduleFile, 'Export-ModuleMember -Function @()')
    New-ModuleManifest -Path (Join-Path $fixtureDirectory "$moduleName.psd1") -RootModule "$moduleName.psm1" -ModuleVersion '1.2.0'
    $env:PSModulePath = "$fixtureRoot$(Get-PathSeparator -PathList)$originalModulePath"
}
AfterAll {
    $env:PSModulePath = $originalModulePath
}

Describe 'PowerShell module fragments' {
    It 'discovers exact module versions and returns booleans' {
        $available = @(& (Join-Path $modules 'Get-PowerShellModule.ps1') -Name $moduleName -RequiredVersion 1.2.0)
        $available.Count | Should -Be 1
        $available[0].Version | Should -Be ([version]'1.2.0')
        $moduleName | & (Join-Path $modules 'Test-PowerShellModule.ps1') -RequiredVersion 1.2.0 | Should -BeTrue
        $moduleName | & (Join-Path $modules 'Test-PowerShellModule.ps1') -RequiredVersion 8.0.0 | Should -BeFalse
    }

    It 'ensures available modules without repository access' {
        $result = @(& (Join-Path $modules 'Install-PowerShellModule.ps1') -Name $moduleName -Version 1.2.0 -Repository 'NotRegisteredFixtureRepository')
        $result.Count | Should -Be 1
        $result[0].Version | Should -Be ([version]'1.2.0')
    }

    It 'does not access the repository during a missing-module dry run' {
        @(& (Join-Path $modules 'Install-PowerShellModule.ps1') -Name $moduleName -Version 8.0.0 -Repository 'NotRegisteredFixtureRepository' -WhatIf).Count | Should -Be 0
        @(& (Join-Path $modules 'Get-PowerShellModule.ps1') -Name $moduleName -RequiredVersion 8.0.0).Count | Should -Be 0
    }

    It 'refuses downgrades and preserves an already current version' {
        { & (Join-Path $modules 'Update-PowerShellModule.ps1') -Name $moduleName -Version 1.0.0 -Repository 'NotRegisteredFixtureRepository' } | Should -Throw
        $result = & (Join-Path $modules 'Update-PowerShellModule.ps1') -Name $moduleName -Version 1.2.0 -Repository 'NotRegisteredFixtureRepository'
        $result.Version | Should -Be ([version]'1.2.0')
    }

    It 'does not import an available module during a dry run' {
        @(& (Join-Path $modules 'Import-PowerShellModule.ps1') -Name $moduleName -Version 1.2.0 -WhatIf).Count | Should -Be 0
        @(Get-Module -Name $moduleName).Count | Should -Be 0
    }

    It 'imports a locally owned fixture and returns its module information' {
        try {
            $module = & (Join-Path $modules 'Import-PowerShellModule.ps1') -Name $moduleName -Version 1.2.0
            $module.Version | Should -Be ([version]'1.2.0')
            @(Get-Module -Name $moduleName).Count | Should -Be 1
        } finally {
            Remove-Module -Name $moduleName -ErrorAction SilentlyContinue
        }
    }
}
