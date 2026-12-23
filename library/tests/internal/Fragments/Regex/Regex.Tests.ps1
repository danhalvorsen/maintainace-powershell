#requires -Version 7.5
BeforeAll {
    Import-Module (Join-Path $PSScriptRoot '../../../../internal/Fragment.psm1')
}

Describe 'Regex fragments' {
    It 'escapes regex literals safely' {
        Escape-RegexLiteral 'a+b' | Should -BeExactly 'a\+b'
        Escape-RegexLiteral '[x]' | Should -BeExactly '\[x]'
    }

    It 'builds reusable regex instances with case and multiline options' {
        $regex = Resolve-RegexPattern -Pattern '^abc$'
        $regex.IsMatch('ABC') | Should -BeTrue
        $strict = Resolve-RegexPattern -Pattern '^abc$' -CaseSensitive
        $strict.IsMatch('ABC') | Should -BeFalse
        $multi = Resolve-RegexPattern -Pattern '^abc$' -Multiline
        $multi.IsMatch("x`nabc`ny") | Should -BeTrue
    }

    It 'tests pattern matches from pattern or pre-built regex' {
        @('module-name', 'BadName') | Test-RegexPatternMatch -Pattern '^[a-z-]+$' -CaseSensitive | Should -Be @($true, $false)
        $regex = Resolve-RegexPattern -Pattern '^\d+\.\d+\.\d+$' -CaseSensitive
        @('1.2.3', 'v1.2.3') | Test-RegexPatternMatch -Regex $regex | Should -Be @($true, $false)
    }

    It 'returns structured matches with groups' {
        $result = @('pkg-1.2.3' | Get-RegexPatternMatch -Pattern '([a-z]+)-(\d+\.\d+\.\d+)')
        $result.Count | Should -Be 1
        $result[0].Value | Should -BeExactly 'pkg-1.2.3'
        $result[0].Groups | Should -Be @('pkg-1.2.3', 'pkg', '1.2.3')
        $result[0].Index | Should -Be 0
    }
}
