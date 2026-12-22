function Find-DependentDotNetTestProject {
    [CmdletBinding()]
    param(
        [Parameter(Mandatory)][string[]]$ChangedProject,
        [Parameter(Mandatory)][AllowEmptyCollection()][string[]]$CandidateProject
    )

    $comparer = if ($IsWindows) { [StringComparer]::OrdinalIgnoreCase } else { [StringComparer]::Ordinal }
    $users = [Collections.Generic.Dictionary[string,Collections.Generic.List[string]]]::new($comparer)
    $tests = [Collections.Generic.HashSet[string]]::new($comparer)
    foreach ($project in $CandidateProject) {
        $info = Get-DotNetTestDependencyInfo $project
        if ($info.IsTest) { $null = $tests.Add($info.Project) }
        foreach ($ref in $info.References) {
            if (-not $users.ContainsKey($ref)) { $users.Add($ref,[Collections.Generic.List[string]]::new()) }
            $users[$ref].Add($info.Project)
        }
    }
    $visited = [Collections.Generic.HashSet[string]]::new($comparer)
    $pending = [Collections.Generic.Queue[string]]::new()
    foreach ($project in $ChangedProject) { $pending.Enqueue((Get-Path $project)) }
    while ($pending.Count) {
        $project = $pending.Dequeue()
        if (-not $visited.Add($project)) { continue }
        if ($tests.Contains($project)) { $project }
        if ($users.ContainsKey($project)) {
            foreach ($user in $users[$project]) { $pending.Enqueue($user) }
        }
    }
}
