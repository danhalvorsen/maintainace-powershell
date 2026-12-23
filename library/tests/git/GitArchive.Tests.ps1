#requires -Version 7.5
BeforeAll {
    Import-Module (Join-Path $PSScriptRoot '../../internal/Fragment.psm1')
    $script = Join-Path (Join-Path $PSScriptRoot '../..') 'git/Export-GitChangeArchive.ps1'
}

Describe 'Git archive feature' {
    BeforeEach {
        $repo = New-Folder -Path (Join-Path $TestDrive ([guid]::NewGuid()))
        $null = Invoke-GitCommand -RepositoryPath $repo -Arguments @('init','--quiet')
        $null = New-File -Path (Join-Path $repo 'tracked.txt') -Content 'tracked'
        $null = Invoke-GitCommand -RepositoryPath $repo -Arguments @('add','--','tracked.txt')
        $null = New-File -Path (Join-Path $repo 'pending.txt') -Content 'pending'
        $deleted = New-File -Path (Join-Path $repo 'deleted.txt') -Content 'deleted'
        $null = Invoke-GitCommand -RepositoryPath $repo -Arguments @('add','--','deleted.txt')
        Remove-File -Path $deleted -Confirm:$false
    }

    It 'creates a zip with changed files and a manifest that tracks archived entries' {
        $result = & $script -RepositoryPath $repo
        $result.ChangedPathCount | Should -Be 3
        $result.ArchivedFileCount | Should -Be 2
        Test-FileSystemPath $result.OutputPath -Kind File | Should -BeTrue

        Add-Type -AssemblyName System.IO.Compression.ZipFile
        $archive = [IO.Compression.ZipFile]::OpenRead($result.OutputPath)
        try {
            $entries = @($archive.Entries.FullName)
            $entries | Should -Contain 'tracked.txt'
            $entries | Should -Contain 'pending.txt'
            $entries | Should -Contain '__git-changes-manifest.json'
            $entries | Should -Not -Contain 'deleted.txt'

            $manifestEntry = $archive.GetEntry('__git-changes-manifest.json')
            $reader = [IO.StreamReader]::new($manifestEntry.Open())
            try {
                $manifest = $reader.ReadToEnd() | ConvertFrom-Json
            } finally {
                $reader.Dispose()
            }

            ($manifest | Where-Object Path -eq 'tracked.txt').Archived | Should -BeTrue
            ($manifest | Where-Object Path -eq 'pending.txt').Archived | Should -BeTrue
            ($manifest | Where-Object Path -eq 'deleted.txt').Archived | Should -BeFalse
        } finally {
            $archive.Dispose()
        }
    }

    It 'supports selecting the compression mode from the feature' {
        $result = & $script -RepositoryPath $repo -CompressionLevel NoCompression
        Test-FileSystemPath $result.OutputPath -Kind File | Should -BeTrue
    }

    It 'refuses a reserved manifest path collision' {
        $null = New-File -Path (Join-Path $repo '__git-changes-manifest.json') -Content 'reserved'
        { & $script -RepositoryPath $repo } | Should -Throw '*Reserved archive entry conflicts*'
    }

    It 'returns no output when there are no changes' {
        $clean = New-Folder -Path (Join-Path $TestDrive 'clean')
        $null = Invoke-GitCommand -RepositoryPath $clean -Arguments @('init','--quiet')
        @(& $script -RepositoryPath $clean).Count | Should -Be 0
    }
}
