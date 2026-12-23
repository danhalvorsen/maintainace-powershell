#requires -Version 7.5
BeforeAll {
    $library = Join-Path $PSScriptRoot '../../..'
    Import-Module (Join-Path $library 'internal/Fragment.psm1')
    $runner = Join-Path $library 'node/mono-repo/Invoke-PnpmChangedPackageScript.ps1'
}

Describe 'Git-driven pnpm build and test' {
    It 'expands staged changes transitively, respects preview, and broadens for shared inputs' {
        $root = New-Folder (Join-Path $TestDrive 'repo')
        $null = Invoke-GitCommand $root @('init','--quiet')
        $null = New-File (Join-Path $root 'pnpm-workspace.yaml') -Content "packages: ['p/*']"
        Write-Json (Join-Path $root 'package.json') @{ name = 'root'; scripts = @{ test = 'exit 1' } }
        foreach ($name in 'core','ui','app','outside') {
            $dir = New-Folder (Join-Path $root "p/$name")
            $m = @{ name=$name; version='1.0.0'; scripts=@{build='node -e "require(''fs'').writeFileSync(''built'',''yes'')"'} }
            if ($name -ne 'ui') { $m.scripts.test = 'node -e "require(''fs'').writeFileSync(''tested'',''yes'')"' }
            if ($name -eq 'ui') { $m.dependencies = @{ core='workspace:*' } }
            if ($name -eq 'app') { $m.devDependencies = @{ ui='workspace:*' } }
            Write-Json (Join-Path $dir 'package.json') $m
        }
        $null = New-File (Join-Path $root 'p/core/source.js')
        $null = Invoke-GitCommand $root @('add','--','p/core/source.js')
        $params = @{ Root=$root; StagedOnly=$true }
        & $runner @params -Script build -WhatIf | Should -BeNullOrEmpty
        Test-FileSystemPath (Join-Path $root 'p/core/built') | Should -BeFalse
        @((& $runner @params -Script build).Name | Sort-Object) | Should -Be @('app','core','ui')
        @((& $runner @params -Script test -WarningVariable skipped).Name | Sort-Object) | Should -Be @('app','core')
        "$skipped" | Should -Match 'no ''test'' script'
        Test-FileSystemPath (Join-Path $root 'p/app/tested') | Should -BeTrue
        Test-FileSystemPath (Join-Path $root 'p/outside/built') | Should -BeFalse
        Test-FileSystemPath (Join-Path $root 'pnpm-lock.yaml') | Should -BeFalse
        $null = Invoke-GitCommand $root @('add','--','pnpm-workspace.yaml')
        @(Get-GitChangedPnpmPackage @params).Count | Should -Be 4
    }
}
