#requires -Version 7.5
BeforeAll {
    Import-Module (Join-Path $PSScriptRoot '../../../../../internal/Fragment.psm1')
}

Describe 'Web tool discovery from package declarations' {
    It 'accepts workspace records and reports exact names, sections and requested ranges' {
        $a = New-File (Join-Path $TestDrive '[site].json') -Content '{"name":"@demo/site","dependencies":{"next":"^15"},"devDependencies":{"vite":"catalog:","vite-plugin-demo":"1"},"peerDependencies":{"webpack":"5.x"},"scripts":{"build":"vite"}}'
        $b = New-File (Join-Path $TestDrive 'other.json') -Content '{"scripts":{"build":"webpack"},"optionalDependencies":{"vite":"~6"}}'
        $records = @($a,$b | ForEach-Object { [pscustomobject]@{ ManifestPath = $_ } } | Get-NodeWebTool)
        $records.Name | Should -Be @('next','vite','webpack','vite')
        $records.Section | Should -Be @('dependencies','devDependencies','peerDependencies','optionalDependencies')
        $records.RequestedVersion | Should -Be @('^15','catalog:','5.x','~6')
        $records[-1].ManifestPath | Should -Be $b
    }

    It 'distinguishes no declarations from a malformed dependency section' {
        $plain = New-File (Join-Path $TestDrive 'plain.json') -Content '{"scripts":{"build":"next build"}}'
        @($plain | Get-NodeWebTool).Count | Should -Be 0
        $invalid = New-File (Join-Path $TestDrive 'invalid.json') -Content '{"dependencies":["vite"]}'
        { Get-NodeWebTool $invalid } | Should -Throw '*dependencies*'
    }
}
