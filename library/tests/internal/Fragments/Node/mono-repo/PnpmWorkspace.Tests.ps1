#requires -Version 7.5
BeforeAll {
    Import-Module (Join-Path $PSScriptRoot '../../../../../internal/Fragment.psm1')
}

Describe 'pnpm workspace discovery' {
    It 'fetches once per root and emits filterable member records without a fixed layout' {
        $root = New-Folder (Join-Path $TestDrive '[web apps]')
        $null = New-File (Join-Path $root 'pnpm-workspace.yaml') -Content "packages: ['sites/*']"
        Mock Invoke-NativeCommand -ModuleName Fragment {
            $workspace = $Arguments[1]
            ConvertTo-Json -InputObject @(
                @{ name = 'root'; path = (Get-DirectoryPrefix $workspace); private = $true }
                @{ name = '@demo/site'; path = (Join-Path $workspace 'sites/site'); version = '1.0.0'; private = $false }
            )
        }
        $records = @($root | Get-PnpmWorkspacePackage)
        $records.Count | Should -Be 1
        ($records | Where-Object Name -eq '@demo/site').ManifestPath | Should -Be (Join-Path $root 'sites/site/package.json')
        $records[0].Private | Should -BeFalse
        Should -Invoke Invoke-NativeCommand -ModuleName Fragment -Times 1 -Exactly -ParameterFilter {
            $Command -eq 'pnpm' -and ($Arguments[2..6] -join ' ') -eq '--recursive list --depth -1 --json'
        }
        @(Get-PnpmWorkspacePackage $root -IncludeRoot).Count | Should -Be 2
    }

    It 'rejects a package directory that is not itself a workspace root' {
        { Get-PnpmWorkspacePackage $TestDrive } | Should -Throw '*pnpm-workspace.yaml*'
    }

    It 'rejects a relative path from pnpm rather than resolving it against the current directory' {
        $root = New-Folder (Join-Path $TestDrive 'relative-output')
        $null = New-File (Join-Path $root 'pnpm-workspace.yaml')
        Mock Invoke-NativeCommand -ModuleName Fragment { '[{"name":"site","path":"sites/site"}]' }
        { Get-PnpmWorkspacePackage $root } | Should -Throw '*fully qualified*'
    }
}
