function Get-GitChange {
    [CmdletBinding(DefaultParameterSetName = 'Working')]
    param(
        [string]$RepositoryPath = '.',
        [Parameter(Mandatory, ParameterSetName = 'Branch')][ValidateNotNullOrWhiteSpace()][string]$BaseBranch,
        [Parameter(ParameterSetName = 'Staged')][switch]$StagedOnly,
        [Parameter(ParameterSetName = 'Unstaged')][switch]$UnstagedOnly,
        [switch]$NoRenames
    )

    $root = Get-GitRoot $RepositoryPath
    if ($BaseBranch) {
        $base = Invoke-GitCommand -RepositoryPath $root -Arguments @('--no-optional-locks','rev-parse','--verify','--end-of-options',"$BaseBranch^{commit}")
        $raw = Invoke-GitCommand -RepositoryPath $root -Arguments @(
            '--no-optional-locks','diff','--name-only','-z'
            if ($NoRenames) { '--no-renames' }
            "$base...HEAD",'--'
        ) -Raw
        foreach ($path in (Split-GitNullRecord -Text $raw)) {
            [pscustomobject]@{ Path = $path; Scope = "Branch($BaseBranch)"; RepositoryPath = $root }
        }
        return
    }
    $raw = Invoke-GitCommand -RepositoryPath $root -Arguments @(
        '--no-optional-locks','status','--porcelain=v1','-z','--untracked-files=all'
        if ($NoRenames) { '--no-renames' }
    ) -Raw
    ConvertFrom-GitStatusRecord -Text $raw -RepositoryPath $root |
        Where-Object { (-not $StagedOnly -or $_.IsStaged) -and (-not $UnstagedOnly -or $_.IsUnstaged) }
}
