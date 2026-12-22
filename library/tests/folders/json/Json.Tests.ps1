#requires -Version 7.5
BeforeAll {
    $json = Join-Path $PSScriptRoot '../../../folders/json'
}

Describe 'Strict JSON CRUD' {
    BeforeEach {
        $manifest = Join-Path $TestDrive 'fixture.json'
        [IO.File]::WriteAllText($manifest, '{"name":"example","created":"2026-12-19T00:00:00Z","array":[1,2],"nullable":null,"A":1,"a":2}')
    }

    It 'adds and removes literal key segments, preserving unrelated values' {
        $manifest |
            & (Join-Path $json 'Set-JsonValue.ps1') -Key @('dependencies', '@scope/name') -Value '1.0.0' |
            Should -Be $manifest
        $manifest | & (Join-Path $json 'Get-JsonValue.ps1') -Key @('dependencies', '@scope/name') |
            Should -Be '1.0.0'
        $manifest | & (Join-Path $json 'Set-JsonValue.ps1') -Key @('scripts', 'build.test') -Value 'tsc' | Out-Null
        $manifest | & (Join-Path $json 'Get-JsonValue.ps1') -Key @('scripts', 'build.test') | Should -Be 'tsc'
        $manifest | & (Join-Path $json 'Remove-JsonValue.ps1') -Key @('dependencies', '@scope/name') | Out-Null
        $document = & (Join-Path $json 'Read-JsonFile.ps1') -Path $manifest
        $document['A'] | Should -Be 1
        $document['a'] | Should -Be 2
        $document['created'] | Should -Be '2026-12-19T00:00:00Z'
        $document['array'].Count | Should -Be 2
        $document['dependencies'].Contains('@scope/name') | Should -BeFalse
    }

    It 'distinguishes null, absent, create-only and update-only' {
        $manifest | & (Join-Path $json 'Test-JsonValue.ps1') -Key @('nullable') | Should -BeTrue
        $manifest | & (Join-Path $json 'Test-JsonValue.ps1') -Key @('absent') | Should -BeFalse
        { $manifest | & (Join-Path $json 'Set-JsonValue.ps1') -Key @('name') -Value 'new' -Mode Create } | Should -Throw
        { $manifest | & (Join-Path $json 'Set-JsonValue.ps1') -Key @('missing') -Value 'new' -Mode Update } | Should -Throw
    }

    It 'rejects invalid JSON without writing and respects WhatIf' {
        $before = [IO.File]::ReadAllText($manifest)
        $manifest | & (Join-Path $json 'Set-JsonValue.ps1') -Key @('name') -Value 'different' -WhatIf
        [IO.File]::ReadAllText($manifest) | Should -Be $before
        [IO.File]::WriteAllText($manifest, '{"name":1,"name":2}')
        { $manifest | & (Join-Path $json 'Set-JsonValue.ps1') -Key @('name') -Value 'different' } | Should -Throw
        [IO.File]::ReadAllText($manifest) | Should -Be '{"name":1,"name":2}'
    }
}
