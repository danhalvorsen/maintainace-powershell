function Get-GitChange {
    [CmdletBinding(DefaultParameterSetName = 'Working')]
    param(
        [string]$RepositoryPath = '.',
        [Parameter(Mandatory, ParameterSetName = 'Branch')][ValidateNotNullOrWhiteSpace()][string]$BaseBranch,
        [Parameter(ParameterSetName = 'Staged')][switch]$StagedOnly,
        [Parameter(ParameterSetName = 'Unstaged')][switch]$UnstagedOnly
    )

    $root = Get-GitRoot $RepositoryPath
    if ($BaseBranch) {
        $base = Invoke-GitCommand -RepositoryPath $root -Arguments @('--no-optional-locks','rev-parse','--verify','--end-of-options',"$BaseBranch^{commit}")
        $raw = Invoke-GitCommand -RepositoryPath $root -Arguments @('--no-optional-locks','diff','--name-only','-z',"$base...HEAD",'--') -Raw
        foreach ($path in (Split-GitNullRecord -Text $raw)) {
            [pscustomobject]@{ Path = $path; Scope = "Branch($BaseBranch)"; RepositoryPath = $root }
        }
        return
    }
    $raw = Invoke-GitCommand -RepositoryPath $root -Arguments @('--no-optional-locks','status','--porcelain=v1','-z','--untracked-files=all') -Raw
    $records = @(Split-GitNullRecord -Text $raw)
    for ($i = 0; $i -lt $records.Count; $i++) {
        $entry = $records[$i]
        $index = $entry[0]
        $worktree = $entry[1]
        if ($index -in 'R','C' -or $worktree -in 'R','C') { $i++ }
        $staged = $index -notin ' ','?'
        $unstaged = $worktree -ne ' '
        if (($StagedOnly -and -not $staged) -or ($UnstagedOnly -and -not $unstaged)) { continue }
        [pscustomobject]@{ Path = $entry.Substring(3); IsStaged = $staged; IsUnstaged = $unstaged; RepositoryPath = $root }
    }
}
