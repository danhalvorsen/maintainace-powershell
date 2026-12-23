function ConvertFrom-GitStatusRecord {
    param([string]$Text, [string]$RepositoryPath)

    $records = @(Split-GitNullRecord -Text $Text)
    for ($i = 0; $i -lt $records.Count; $i++) {
        $entry = $records[$i]
        $index = $entry[0]
        $worktree = $entry[1]
        if ($index -in 'R','C' -or $worktree -in 'R','C') { $i++ }
        [pscustomobject]@{
            Status = $entry.Substring(0, 2)
            Path = $entry.Substring(3)
            IsStaged = $index -notin ' ','?'
            IsUnstaged = $worktree -ne ' '
            RepositoryPath = $RepositoryPath
        }
    }
}
