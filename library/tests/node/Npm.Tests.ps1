#requires -Version 7.5
BeforeAll {
    $root = (Resolve-Path -LiteralPath (Join-Path $PSScriptRoot '../..')).ProviderPath
    $node = Join-Path $root 'node'
    $composer = Join-Path (Split-Path -Parent $root) 'Composer.ps1'
}

Describe 'Npm workspace initialization' {
    It 'materializes templates, emits a single workspace path and preserves custom edits' {
        $workspace = Join-Path $TestDrive 'test workspace'
        $parameters = @{ Path = $workspace; Name = 'workspace'; Modules = @('alpha', 'beta') }
        @(& $composer -ScriptPath (Join-Path $node 'New-NpmWorkspace.ps1') -Parameters $parameters -Logging).Count | Should -Be 1
        foreach ($path in @('package.json', 'base.tsconfig.json', 'packages/alpha/src/index.ts', 'packages/alpha/test',
                'packages/alpha/package.json', 'packages/alpha/tsconfig.json', 'application/package.json', 'application/src/index.ts')) {
            Test-Path -LiteralPath (Join-Path $workspace $path) | Should -BeTrue
        }
        $manifest = Join-Path $workspace 'packages/alpha/package.json'
        $manifest |
            & (Join-Path $node 'Package/Set-NpmDependency.ps1') -Kind Development -Name '@scope/dep' -Version '1.2.3' |
            & (Join-Path $node 'Package/Set-NpmScript.ps1') -Name 'check' -Command 'tsc --noEmit' |
            Out-Null
        $before = [IO.File]::ReadAllText($manifest)
        & $composer -ScriptPath (Join-Path $node 'New-NpmWorkspace.ps1') -Parameters $parameters | Should -Be $workspace
        [IO.File]::ReadAllText($manifest) | Should -Be $before
        $manifest | & (Join-Path $node 'Package/Get-NpmDependency.ps1') -Kind Development -Name '@scope/dep' | Should -Be '1.2.3'
        @($workspace | & (Join-Path $node 'Get-NpmWorkspacePackage.ps1')).Count | Should -Be 3
        Test-Path -LiteralPath (Join-Path $workspace 'node_modules') | Should -BeFalse
    }

    It 'does not create anything during a composition dry run' {
        $workspace = Join-Path $TestDrive 'dry-run'
        & $composer -ScriptPath (Join-Path $node 'New-NpmWorkspace.ps1') -Parameters @{ Path = $workspace } -WhatIf
        Test-Path -LiteralPath $workspace | Should -BeFalse
    }

    It 'rejects duplicate workspace package names before creating a module' {
        $workspace = Join-Path $TestDrive 'duplicates'
        $workspace | & (Join-Path $node 'New-NpmWorkspace.ps1') -Modules @('alpha') | Out-Null
        { $workspace | & (Join-Path $node 'New-NpmModule.ps1') -Name 'other' -PackageName 'alpha' } | Should -Throw
        Test-Path -LiteralPath (Join-Path $workspace 'packages/other') | Should -BeFalse
    }
}

Describe 'Versioned npm template profiles' {
    It 'discovers all baseline profiles and selects an exact version' {
        $catalog = Join-Path $node 'Templates/Get-NpmTemplateProfile.ps1'
        $profiles = @(& $catalog)
        $profiles.Count | Should -BeGreaterThan 3
        $profile = & $catalog -Id 'module-src-root' -Version '1.0.0'
        $profile.Kind | Should -BeExactly 'Module'
    }

    It 'materializes matching src-root exports and tsconfig without changing default templates' {
        $workspace = Join-Path $TestDrive 'profile-workspace'
        $null = & (Join-Path $node 'New-NpmWorkspace.ps1') -Path $workspace -Modules @('standard')
        $manifest = & (Join-Path $node 'New-NpmModule.ps1') -Root $workspace -Name 'compact' -Profile 'module-src-root'
        $package = Get-Content -LiteralPath $manifest -Raw | ConvertFrom-Json -AsHashtable
        $package.exports['.'].default | Should -BeExactly './dist/index.js'
        $config = Get-Content -LiteralPath (Join-Path $workspace 'packages/compact/tsconfig.json') -Raw | ConvertFrom-Json -AsHashtable
        $config.extends | Should -BeExactly '../../base.tsconfig.json'
        $config.compilerOptions.rootDir | Should -BeExactly 'src'
        $standard = Get-Content -LiteralPath (Join-Path $workspace 'packages/standard/package.json') -Raw | ConvertFrom-Json -AsHashtable
        $standard.exports['.'].default | Should -BeExactly './dist/src/index.js'
    }

    It 'rejects unknown or wrong-kind workspace module profiles before creating files' {
        $workspace = Join-Path $TestDrive 'bad-profile'
        { & (Join-Path $node 'New-NpmWorkspace.ps1') -Path $workspace -Modules @('a') -ModuleProfile 'missing' } | Should -Throw
        { & (Join-Path $node 'New-NpmWorkspace.ps1') -Path $workspace -Modules @('a') -ModuleProfile 'program' } | Should -Throw
        Test-Path -LiteralPath $workspace | Should -BeFalse
    }

    It 'rejects conflicting catalog identities' {
        $templates = Join-Path $TestDrive 'catalog'
        Copy-Item -LiteralPath (Join-Path $root 'templates') -Destination $templates -Recurse
        Copy-Item -LiteralPath (Join-Path $templates 'npm/profiles/module.json') -Destination (Join-Path $templates 'npm/profiles/duplicate.json')
        { & (Join-Path $node 'Templates/Get-NpmTemplateProfile.ps1') -TemplateRoot $templates } | Should -Throw
    }

    It 'exports the established helpers and the shared npm command and dependency operations' {
        $module = Import-Module (Join-Path $node 'Internal/Npm.psd1') -DisableNameChecking -PassThru -Scope Local -ErrorAction Stop
        ($module.ExportedFunctions.Keys | Sort-Object) -join ',' | Should -BeExactly 'Assert-NpmPackageName,Assert-NpmWorkspaceName,Get-NpmDependencyKey,Get-NpmManifestPath,Invoke-NpmCommand'
    }
}

Describe 'Npm command execution' {
    BeforeEach {
        Import-Module (Join-Path $node 'Internal/Npm.psd1') -DisableNameChecking
        $manifest = Join-Path $TestDrive 'package.json'
        [IO.File]::WriteAllText($manifest, '{}')
        Mock Invoke-NativeCommand -ModuleName Npm { 'npm progress' }
    }

    It 'previews without a launch and returns only the manifest on success' {
        $runner = Join-Path $node 'Invoke-NpmScript.ps1'
        @($manifest | & $runner -Name build -WhatIf).Count | Should -Be 0
        Should -Invoke Invoke-NativeCommand -ModuleName Npm -Times 0 -Exactly
        @($manifest | & $runner -Name build) | Should -Be @($manifest)
        Should -Invoke Invoke-NativeCommand -ModuleName Npm -Times 1 -Exactly -ParameterFilter {
            $Command -eq 'npm' -and $Arguments.Count -eq 4 -and $Arguments[0] -eq '--prefix' -and
            $Arguments[2] -eq 'run' -and $Arguments[3] -eq 'build'
        }
    }
}

Describe 'Composer logging' {
    It 'keeps operation diagnostics without repeated module-import chatter' {
        $workspace = Join-Path $TestDrive 'logged-workspace'
        $records = @(& $composer -ScriptPath (Join-Path $node 'New-NpmWorkspace.ps1') -Parameters @{ Path = $workspace } -Logging 4>&1)
        $verbose = @($records | Where-Object { $_ -is [System.Management.Automation.VerboseRecord] })
        $verbose.Count | Should -BeGreaterThan 0
        @($verbose | Where-Object Message -like 'Importing function*').Count | Should -Be 0
        @($records | Where-Object { $_ -is [string] }).Count | Should -Be 1
    }
}
