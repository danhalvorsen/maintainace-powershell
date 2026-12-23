#requires -Version 7.5
BeforeAll {
    Import-Module (Join-Path $PSScriptRoot '../../../../../internal/Fragment.psm1')
    $actions = Join-Path $PSScriptRoot '../../../../../folders/actions'
}

Describe 'Importable filesystem actions' {
    It 'round-trips marked and unmarked text without altering bytes or overwriting by default' {
        foreach ($encoding in [Text.UTF8Encoding]::new($false), [Text.UTF8Encoding]::new($true), [Text.Encoding]::Unicode) {
            $path = Join-Path $TestDrive ("[$([guid]::NewGuid())].txt")
            [IO.File]::WriteAllText($path, "abc`r`n", $encoding)
            $expected = [Convert]::ToHexString([IO.File]::ReadAllBytes($path))
            $file = Read-TextFile $path -StrictUtf8
            { Write-TextFile $path 'conflict' } | Should -Throw
            Write-TextFile $path 'preview' -Mode ReplaceExisting -WhatIf
            [Convert]::ToHexString([IO.File]::ReadAllBytes($path)) | Should -Be $expected
            Write-TextFile $path $file.Text -Encoding $file.Encoding -Mode ReplaceExisting
            [Convert]::ToHexString([IO.File]::ReadAllBytes($path)) | Should -Be $expected
        }
    }

    It 'imports a literal PSD1 and rejects malformed data' {
        $catalog = New-File (Join-Path $TestDrive '[catalog].psd1') -Content "@{ Example = 'value' }"
        (Read-PowerShellDataFile $catalog).Example | Should -Be 'value'
        Write-TextFile $catalog '@{' -Mode ReplaceExisting
        { Read-PowerShellDataFile $catalog } | Should -Throw
    }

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

    It 'reads metadata and hash and moves files through script wrappers' {
        $source = New-File -Path (Join-Path $TestDrive 'content.txt') -Content 'abc'
        $metadata = $source | & (Join-Path $actions 'Get-FileMetadata.ps1')
        $metadata.Path | Should -BeExactly $source
        $metadata.Name | Should -BeExactly 'content.txt'
        $metadata.Length | Should -Be 3
        $hash = $source | & (Join-Path $actions 'Get-FileContentHash.ps1')
        $hash.Path | Should -BeExactly $source
        $hash.Algorithm | Should -BeExactly 'SHA256'
        $hash.Hash | Should -BeExactly 'BA7816BF8F01CFEA414140DE5DAE2223B00361A396177A9CB410FF61F20015AD'
        $target = Join-Path $TestDrive 'moved.txt'
        @(& (Join-Path $actions 'Move-File.ps1') -Path $source -Destination $target).Count | Should -Be 1
        Test-Path -LiteralPath $source | Should -BeFalse
        Test-Path -LiteralPath $target | Should -BeTrue
        & (Join-Path $actions 'Move-File.ps1') -Path $target -Destination $source -WhatIf
        Test-Path -LiteralPath $target | Should -BeTrue
    }
}
