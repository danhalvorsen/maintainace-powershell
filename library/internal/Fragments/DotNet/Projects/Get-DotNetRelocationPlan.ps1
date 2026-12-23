function Get-DotNetRelocationPlan {
    [CmdletBinding()]
    param([Parameter(Mandatory)][string]$Solution, [Parameter(Mandatory)][string[]]$SearchFolder)

    $solutionPath = Get-Solution $Solution
    $root = Get-DirectoryPrefix (Get-PathPart $solutionPath -Part Parent)
    $comparer = if ($IsWindows) { [StringComparer]::OrdinalIgnoreCase } else { [StringComparer]::Ordinal }
    $comparison = if ($IsWindows) { [StringComparison]::OrdinalIgnoreCase } else { [StringComparison]::Ordinal }
    $roots = @(foreach ($folder in $SearchFolder) {
        Get-DirectoryPrefix (Get-Path $folder -Existing)
    })
    $members = [Collections.Generic.Dictionary[string,string]]::new($comparer)
    $destinations = [Collections.Generic.HashSet[string]]::new($comparer)
    $document = Read-DotNetPathDocument $solutionPath
    $index = [Lazy[object]]::new([Func[object]]{ Get-RelocationFileIndex $roots })
    $projects = @(foreach ($entry in Get-DotNetPathEntry $solutionPath $document.Original) {
        Resolve-DotNetSolutionMember $solutionPath $entry $roots $comparison $index
    })
    $edits = @(foreach ($project in $projects) {
        if (-not $destinations.Add($project.Path)) { throw "Multiple solution entries resolve to '$($project.Path)'." }
        $members.Add($project.OldPath,$project.Path)
        if (-not $comparer.Equals($project.OldPath,$project.Path)) {
            [pscustomobject]@{ Entry = $project.Entry; Target = $project.Path }
        }
    })
    if ($edits.Count) { New-DotNetPathEditPlan $document $edits }
    foreach ($project in $projects) {
        if ($project.Path.StartsWith($root,$comparison)) {
            Get-DotNetReferenceRelocationPlan $project $members $roots $index
        }
    }
}
