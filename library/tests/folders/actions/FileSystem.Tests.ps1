#requires -Version 7.5
BeforeAll {
    Import-Module (Join-Path $PSScriptRoot '../../../internal/Fragment.psm1')
    $fs = Join-Path $PSScriptRoot '../../../folders/actions'
}

Describe 'Filesystem fragments' {
    It 'creates and discovers literal paths without changing the location' {
        $location = (Get-Location).Path
        $folder = Join-Path $TestDrive 'folder [one]'
        $output = @($folder | & (Join-Path $fs 'New-Folder.ps1'))
        $output.Count | Should -Be 1
        $output[0] | Should -Be $folder
        @($TestDrive | & (Join-Path $fs 'Get-Folder.ps1') -Pattern 'folder*') | Should -Contain $folder
        (Get-Location).Path | Should -Be $location
    }

    It 'inserts files and preserves existing content' {
        $source = Join-Path $TestDrive 'file.txt'
        [IO.File]::WriteAllText($source, 'original')
        $target = Join-Path $TestDrive 'copy'
        $target | & (Join-Path $fs 'Insert-File.ps1') -Files @($source) | Should -Be $target
        [IO.File]::WriteAllText($source, 'changed')
        $target | & (Join-Path $fs 'Insert-File.ps1') -Files @($source) -Verbose | Should -Be $target
        [IO.File]::ReadAllText((Join-Path $target 'file.txt')) | Should -Be 'original'
    }

    It 'supports WhatIf and explicit deletion' {
        $folder = Join-Path $TestDrive 'delete-me'
        @($folder | & (Join-Path $fs 'New-Folder.ps1') -WhatIf).Count | Should -Be 0
        Test-Path -LiteralPath $folder | Should -BeFalse
        $null = $folder | & (Join-Path $fs 'New-Folder.ps1')
        $file = Join-Path $folder 'child.txt'
        $null = $file | & (Join-Path $fs 'New-File.ps1')
        { $folder | & (Join-Path $fs 'Remove-Folder.ps1') -Confirm:$false } | Should -Throw
        $folder | & (Join-Path $fs 'Remove-Folder.ps1') -Recurse -Confirm:$false
        Test-Path -LiteralPath $folder | Should -BeFalse
    }

    It 'rejects a volume root' {
        $volume = Get-PathPart $TestDrive -Part Root
        { & (Join-Path $fs 'Remove-Folder.ps1') -Path $volume -Recurse -Confirm:$false } | Should -Throw
    }
}
