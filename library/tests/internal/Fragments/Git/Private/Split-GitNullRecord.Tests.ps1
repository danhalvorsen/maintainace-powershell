#requires -Version 7.5
BeforeAll {
    Import-Module (Join-Path $PSScriptRoot '../../../../../internal/Fragment.psm1')
}

Describe 'Git NUL-delimited records' {
    It 'projects a rename destination before filtering and consumes its source record' {
        InModuleScope Fragment {
            $changes = @(ConvertFrom-GitStatusRecord "RM new name`0old name`0?? untracked`0" 'repo')
            $changes.Path | Should -Be @('new name','untracked')
            ($changes | Where-Object IsStaged).Path | Should -Be 'new name'
            @($changes | Where-Object IsUnstaged).Count | Should -Be 2
        }
    }
    It 'preserves whitespace and embedded newlines and emits nothing for empty output' {
        InModuleScope Fragment {
            $paths = @(' leading space', "embedded`nnewline", 'trailing space ')
            @(Split-GitNullRecord -Text (($paths -join "`0") + "`0")) | Should -BeExactly $paths
            @(Split-GitNullRecord -Text '').Count | Should -Be 0
        }
    }
}
