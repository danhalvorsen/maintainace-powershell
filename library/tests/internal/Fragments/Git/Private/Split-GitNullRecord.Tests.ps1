#requires -Version 7.5
BeforeAll {
    Import-Module (Join-Path $PSScriptRoot '../../../../../internal/Fragment.psm1')
}

Describe 'Git NUL-delimited records' {
    It 'preserves whitespace and embedded newlines and emits nothing for empty output' {
        InModuleScope Fragment {
            $paths = @(' leading space', "embedded`nnewline", 'trailing space ')
            @(Split-GitNullRecord -Text (($paths -join "`0") + "`0")) | Should -BeExactly $paths
            @(Split-GitNullRecord -Text '').Count | Should -Be 0
        }
    }
}
