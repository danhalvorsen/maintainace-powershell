#requires -Version 7.5
BeforeAll {
    Import-Module (Join-Path $PSScriptRoot '../../../internal/Fragment.psm1')
    $script = Join-Path (Join-Path $PSScriptRoot '../../..') 'utilities/filesystem/Show-FolderTree.ps1'
}

Describe 'Show-FolderTree wrapper feature' {
    It 'prints a visual tree for directories' {
        $root = New-Folder -Path (Join-Path $TestDrive 'tree-root')
        $null = New-Folder -Path (Join-Path $root 'alpha')
        $null = New-Folder -Path (Join-Path $root 'alpha/beta')

        $output = @(& $script -Path $root -Ascii)
        ($output -join "`n") | Should -Match 'alpha'
        ($output -join "`n") | Should -Match 'beta'
    }

    It 'includes files when requested' {
        $root = New-Folder -Path (Join-Path $TestDrive 'tree-with-files')
        $null = New-Folder -Path (Join-Path $root 'folder')
        $null = New-File -Path (Join-Path $root 'folder/file.txt') -Content 'x'

        $output = @(& $script -Path $root -IncludeFiles -Ascii)
        ($output -join "`n") | Should -Match 'file.txt'
    }
}
