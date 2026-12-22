#requires -Version 7.5
Describe 'Certificate compatibility contract' {
    It 'preserves every parameter and delegates to the canonical fragment' {
        $libraryRoot = (Resolve-Path -LiteralPath (Join-Path $PSScriptRoot '../..')).ProviderPath
        $canonical = Join-Path $libraryRoot 'certificates/New-SelfSignedSigningCertificate.ps1'
        $wrapper = Join-Path (Split-Path -Parent $libraryRoot) 'certificates/New-SelfSignedSigningCertificate.ps1'
        $tokens = $null
        $errors = $null
        $definition = [System.Management.Automation.Language.Parser]::ParseFile($canonical, [ref]$tokens, [ref]$errors)
        $errors.Count | Should -Be 0
        $compatibility = [System.Management.Automation.Language.Parser]::ParseFile($wrapper, [ref]$tokens, [ref]$errors)
        $errors.Count | Should -Be 0
        ($compatibility.ParamBlock.Extent.Text) | Should -BeExactly $definition.ParamBlock.Extent.Text
        $compatibility.EndBlock.Extent.Text | Should -Match '@PSBoundParameters'
        $compatibility.EndBlock.Extent.Text | Should -Not -Match 'PKI\\New-SelfSignedCertificate'
    }
}
