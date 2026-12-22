function Get-GitRoot {
    [CmdletBinding()]
    param([string]$RepositoryPath = '.')

    $output = Invoke-GitCommand -RepositoryPath $RepositoryPath -Arguments @('rev-parse','--show-toplevel') -Raw
    Get-Path ($output -creplace '\r?\n\z','') -Existing
}
