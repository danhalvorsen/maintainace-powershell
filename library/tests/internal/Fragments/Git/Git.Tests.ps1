#requires -Version 7.5
BeforeAll {
    Import-Module (Join-Path $PSScriptRoot '../../../../internal/Fragment.psm1')
}

Describe 'Git change and ownership fragments' {
    BeforeEach {
        $repo = New-Folder -Path (Join-Path $TestDrive ([guid]::NewGuid()))
        $null = Invoke-GitCommand -RepositoryPath $repo -Arguments @('init','--quiet')
        $app = New-Folder -Path (Join-Path $repo 'nested app')
        $source = Join-Path $app 'file [one].txt'
    }

    It 'reports one record even when both index and working tree changed, and enumerates untracked files' {
        @(Get-GitChange -RepositoryPath $repo).Count | Should -Be 0
        $null = New-File -Path $source -Content 'staged'
        $null = Invoke-GitCommand -RepositoryPath $repo -Arguments @('add','--','nested app')
        $other = New-File -Path (Join-Path $app 'other.txt') -Content 'new'
        $null = Copy-File -Path $other -Destination $source -Overwrite
        $staged = @(Get-GitChange -RepositoryPath $app -StagedOnly)
        $staged.Count | Should -Be 1
        $staged[0].Path | Should -BeExactly 'nested app/file [one].txt'
        $staged[0].Status | Should -BeExactly 'AM'
        $staged[0].IsUnstaged | Should -BeTrue
        $unstaged = @(Get-GitChange -RepositoryPath $repo -UnstagedOnly)
        $unstaged.Count | Should -Be 2
        ($unstaged | Where-Object Path -eq 'nested app/other.txt').IsStaged | Should -BeFalse
        ($unstaged | Where-Object Path -eq 'nested app/other.txt').Status | Should -BeExactly '??'
    }

    It 'resolves a pipeline against its originating repository and stops at the nearest matching level' {
        Write-Json -Path (Join-Path $repo 'package.json') -Value @{ name = 'root' }
        Write-Json -Path (Join-Path $app 'package.json') -Value @{ name = 'nested' }
        $null = New-File -Path (Join-Path $app 'Service.csproj') -Content '<Project/>'
        $null = New-File -Path $source -Content 'new'
        $changes = @(Get-GitChange -RepositoryPath $repo | Where-Object Path -like 'nested app/*')
        $projects = @($changes | Resolve-GitProject)
        $projects.Count | Should -Be 2
        $projects.Name | Should -Contain 'nested'
        $projects.Name | Should -Contain 'Service'
        ($changes | Resolve-GitProject -Type Node).ProjectFile | Should -Be 'nested app/package.json'
        @(Resolve-GitProject -RepositoryPath $repo -Path 'node_modules/vendor/file').Count | Should -Be 0
        { Resolve-GitProject -RepositoryPath $repo -Path '../other/file' } | Should -Throw '*not contained in root*'
        (Resolve-GitProject -RepositoryPath $repo -Path 'nested app/deleted/file.txt' -Type Node).Name | Should -Be 'nested'
        (Resolve-GitProject -RepositoryPath $repo -Path '.' -Type Node).Directory | Should -Be '.'
        { Get-GitChange -RepositoryPath $repo -BaseBranch missing } | Should -Throw
    }

    It 'distinguishes existing inventory from deleted manifests without changing the extension policy' {
        $project = New-File (Join-Path $app 'Build.PROJ') -Content '<Project/>'
        $null = New-File (Join-Path $app 'Build.proj.user')
        @(Get-GitDotNetProjectFile $repo) | Should -Be @($project)
        $null = Invoke-GitCommand $repo @('add','--','nested app')
        Remove-File $project -Confirm:$false
        $changes = @(Get-GitChange -RepositoryPath $repo -UnstagedOnly)
        @(Get-GitChangedDotNetProjectPath $repo $changes) | Should -Be @($project)
        @(Get-GitDotNetProjectFile $repo).Count | Should -Be 0
    }

    It 'projects archive records with status and default archived markers' {
        $null = New-File -Path $source -Content 'staged'
        $null = Invoke-GitCommand -RepositoryPath $repo -Arguments @('add','--','nested app')
        $null = New-File -Path (Join-Path $repo 'new.txt') -Content 'new'
        $records = @(Get-GitChangeArchiveRecord -RepositoryPath $repo -NoRenames)
        $records.Count | Should -Be 2
        ($records | Where-Object Path -eq 'nested app/file [one].txt').Status | Should -BeExactly 'A '
        ($records | Where-Object Path -eq 'new.txt').Status | Should -BeExactly '??'
        @($records | Where-Object Archived).Count | Should -Be 0
    }
}
