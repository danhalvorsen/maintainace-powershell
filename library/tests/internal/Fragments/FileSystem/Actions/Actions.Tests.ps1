#requires -Version 7.5
BeforeAll {
    Import-Module (Join-Path $PSScriptRoot '../../../../../internal/Fragment.psm1')
    $actions = Join-Path $PSScriptRoot '../../../../../folders/actions'
}

Describe 'Importable filesystem actions' {
    It 'composes creation, copying, lookup and removal on literal paths' {
        $source = Join-Path $TestDrive '[source].txt'
        $null = $source | New-File -Content 'first'
        $null = $source | & (Join-Path $actions 'New-File.ps1') -Content 'must not replace'
        $folder = Join-Path $TestDrive 'new folder'
        $copy = Join-Path $folder '[source].txt'
        @($folder | Add-FolderFile -Files $source | Get-File) | Should -Be @($copy)
        $replacement = New-File -Path (Join-Path $TestDrive 'replacement.txt') -Content 'second'
        $null = Copy-File -Path $replacement -Destination $source -Overwrite
        $source | Copy-File -Destination $copy | Should -Be $copy
        [IO.File]::ReadAllText($copy) | Should -Be 'first'
        $TestDrive | Get-Folder | Should -Contain $folder
        $folder | Get-TreeFile | Remove-File -Confirm:$false
        $copy | Test-FileSystemPath -Kind File | Should -BeFalse
        $folder | Remove-Folder -Confirm:$false
        $folder | Test-FileSystemPath | Should -BeFalse
    }

    It 'preserves inherited preview and multi-item binding through the script boundary' {
        $paths = 'a','b' | ForEach-Object { Join-Path $TestDrive $_ }
        & {
            $WhatIfPreference = $true
            $paths | & (Join-Path $actions 'New-Folder.ps1')
        } | Should -BeNullOrEmpty
        foreach ($path in $paths) { Test-Path -LiteralPath $path | Should -BeFalse }
        @($paths | & (Join-Path $actions 'New-Folder.ps1')) | Should -Be $paths
    }
}
