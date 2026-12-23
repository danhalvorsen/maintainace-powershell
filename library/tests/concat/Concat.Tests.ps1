#requires -Version 7.5
BeforeAll {
    $libraryRoot = (Resolve-Path -LiteralPath (Join-Path $PSScriptRoot '../..')).ProviderPath
    $concat = Join-Path (Split-Path -Parent $libraryRoot) 'concat.ps1'
    $tree = Join-Path $libraryRoot 'folders/actions/Get-TreeFile.ps1'
    $select = Join-Path $libraryRoot 'concat/Query/Select-ConcatFile.ps1'
    $policy = Get-Content -LiteralPath (Join-Path $libraryRoot 'templates/concat/default.json') -Raw | ConvertFrom-Json -AsHashtable
}
Describe 'Repository concatenation' {
    BeforeEach {
        $root = Join-Path $TestDrive ([guid]::NewGuid().ToString('N'))
        $output = Join-Path $root 'repo-concat.txt'
        foreach ($file in @('b.csproj', 'a.slnx', 'Build.props', 'Module.psd1', 'packages/module/src/index.ts',
                'node_modules/library/private.ts', '.nuget/packages/cache.cs', 'packages/legacy.1.0/legacy.nupkg',
                'packages/legacy.1.0/library.cs', '.npmrc', 'appsettings.Development.json', 'repo-concat-old.txt')) {
            $path = Join-Path $root $file
            $null = New-Item -ItemType Directory -Path (Split-Path -Parent $path) -Force
            [IO.File]::WriteAllText($path, "fixture: $file")
        }
    }
    It 'includes projects and source packages while pruning caches and sensitive files' {
        $null = & $concat -Root $root -OutputPath $output
        $text = [IO.File]::ReadAllText($output)
        foreach ($file in @('a.slnx', 'b.csproj', 'Build.props', 'Module.psd1', 'packages/module/src/index.ts')) {
            $text | Should -Match ([regex]::Escape("===== BEGIN FILE: $file ====="))
        }
        foreach ($file in @('node_modules/', '.nuget/', 'legacy.1.0/', '.npmrc', 'appsettings.Development.json', 'repo-concat-old.txt')) {
            $text | Should -Not -Match ([regex]::Escape($file))
        }
        $before = $text
        $null = & $concat -Root $root -OutputPath $output
        [IO.File]::ReadAllText($output) | Should -BeExactly $before
    }
    It 'applies relative include and exclude filters without bypassing the default exclusions' {
        $null = & $concat -Root $root -OutputPath $output -Include @('*.csproj', 'packages/*', '.npmrc') -Exclude @('packages/*')
        $text = [IO.File]::ReadAllText($output)
        $text | Should -Match 'Included files: 1'
        $text | Should -Match 'BEGIN FILE: b\.csproj'
        $text | Should -Not -Match 'BEGIN FILE: \.npmrc'
    }
    It 'supports additional directory exclusions for tree traversal' {
        $null = & $concat -Root $root -OutputPath $output -ExcludeDirectories @('packages')
        $text = [IO.File]::ReadAllText($output)
        $text | Should -Not -Match 'BEGIN FILE: packages/module/src/index\.ts'
        $text | Should -Match 'BEGIN FILE: b\.csproj'
    }
    It 'writes nothing on WhatIf and refuses to overwrite unrelated files' {
        $null = & $concat -Root $root -OutputPath $output -WhatIf
        Test-Path -LiteralPath $output | Should -BeFalse
        $target = Join-Path $root 'b.csproj'
        { & $concat -Root $root -OutputPath $target } | Should -Throw
        [IO.File]::ReadAllText($target) | Should -BeExactly 'fixture: b.csproj'
    }
    It 'provides reusable absolute-path traversal with directory pruning' {
        $paths = @(& $tree -Root $root -ExcludeDirectories @('node_modules', '.nuget') -ExcludeDirectoryContaining @('*.nupkg'))
        $paths | Should -Contain (Join-Path $root 'packages/module/src/index.ts')
        @($paths | Where-Object { $_ -match 'node_modules|legacy\.1\.0|\.nuget' }).Count | Should -Be 0
    }
    It 'supports explicit extension filtering during selection' {
        $paths = @(& $tree -Root $root -DirectoryFilter $policy.excludedDirectories -ExcludeDirectoryContaining $policy.excludeDirectoryContaining)
        $selected = @($paths | & $select -Root $root -Policy $policy -FileExtensionFilter 'csproj')
        $selected.Count | Should -Be 1
        $selected[0] | Should -Be (Join-Path $root 'b.csproj')
    }
    It 'writes a valid empty snapshot' {
        $null = & $concat -Root $root -OutputPath $output -Include @('no-such-file')
        [IO.File]::ReadAllText($output) | Should -Match 'Included files: 0'
    }
}
