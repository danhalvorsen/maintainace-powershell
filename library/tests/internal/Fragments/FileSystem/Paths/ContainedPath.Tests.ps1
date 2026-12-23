#requires -Version 7.5
BeforeAll {
    Import-Module (Join-Path $PSScriptRoot '../../../../../internal/Fragment.psm1')
}

Describe 'Filesystem containment contracts' {
    It 'normalizes absolute paths without requiring existence or resolving relative input' {
        $missing = Join-Path $TestDrive '[absent]'
        $root = Get-PathPart $missing -Part Root
        @($root, "$missing$(Get-PathSeparator)" | Get-NormalizedAbsolutePath) | Should -Be @($root, $missing)
        { Get-NormalizedAbsolutePath 'relative/path' } | Should -Throw '*fully qualified*'
        if ($IsWindows) {
            { Get-NormalizedAbsolutePath 'C:relative' } | Should -Throw '*fully qualified*'
        }
    }

    It 'extracts names and parents literally without requiring paths to exist' {
        $dir = Join-Path $TestDrive '[absent]'
        $path = Join-Path $dir 'Accounts.Api.csproj'
        @($path, "$dir$(Get-PathSeparator)" | Get-PathPart) | Should -Be @('Accounts.Api.csproj','[absent]')
        Get-PathPart $path -Part BaseName | Should -Be 'Accounts.Api'
        Get-PathPart $path -Part Extension | Should -Be '.csproj'
        Get-PathPart $path -Part Parent | Should -Be $dir
    }

    It 'resolves missing descendants against the explicit root, not the current directory' {
        $root = (New-Item -ItemType Directory -Path (Join-Path $TestDrive 'repo')).FullName
        $info = Resolve-ContainedPath $root 'old/../deleted.txt'
        $info.FullPath | Should -Be (Join-Path $root 'deleted.txt')
        $info.RelativePath | Should -Be 'deleted.txt'
        (Resolve-ContainedPath $root '.').RelativePath | Should -Be '.'
        { Resolve-ContainedPath $root '../repo-copy/file' } | Should -Throw '*not contained*'
        { Get-RelativePath $root $info.FullPath } | Should -Throw '*not found*'
        { Get-RelativePath $root $root } | Should -Throw '*not contained*'
    }

    It 'round trips missing sibling paths without containment or current-directory resolution' {
        $owner = Join-Path $TestDrive 'group [A]'
        $target = Join-Path $TestDrive 'group B/Lib.csproj'
        $delta = Get-PathDifference $owner $target
        $delta | Should -Be (Join-Path '..' 'group B/Lib.csproj')
        Resolve-PathFromBase $owner '..\group B\Lib.csproj' -PortableSeparators | Should -BeExactly $target
    }

    It 'splits portable path separators into stable segments' {
        @(Split-PortablePath 'one/two\three') | Should -Be @('one','two','three')
        @(Split-PortablePath '/one//two\' -SkipEmpty) | Should -Be @('one','two')
    }
}
