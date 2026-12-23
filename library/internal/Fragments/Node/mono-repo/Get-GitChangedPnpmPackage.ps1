function Get-GitChangedPnpmPackage {
    [CmdletBinding(DefaultParameterSetName = 'Working')]
    param(
        [Parameter(Mandatory, Position = 0)][string]$Root,
        [Parameter(Mandatory, ParameterSetName = 'Branch')][ValidateNotNullOrWhiteSpace()][string]$BaseBranch,
        [Parameter(ParameterSetName = 'Staged')][switch]$StagedOnly,
        [Parameter(ParameterSetName = 'Unstaged')][switch]$UnstagedOnly
    )

    $workspace = Get-NormalizedAbsolutePath (Get-Path $Root -Existing)
    $packages = @(Get-PnpmWorkspacePackage $workspace)
    $repo = Get-GitRoot $workspace
    $query = @{ RepositoryPath = $repo; NoRenames = $true }
    foreach ($key in 'BaseBranch','StagedOnly','UnstagedOnly') {
        if ($PSBoundParameters.ContainsKey($key)) { $query[$key] = $PSBoundParameters[$key] }
    }
    $comparer = if ($IsWindows) { [StringComparer]::OrdinalIgnoreCase } else { [StringComparer]::Ordinal }
    $byDirectory = [Collections.Generic.Dictionary[string,object]]::new($comparer)
    foreach ($package in $packages) { $byDirectory.Add($package.Path, $package) }
    $seeds = [Collections.Generic.HashSet[string]]::new([StringComparer]::Ordinal)
    foreach ($change in Get-GitChange @query) {
        $path = (Resolve-ContainedPath $repo $change.Path).FullPath
        $directory = Get-PathPart $path -Part Parent
        $owner = $null
        while ($directory -and -not $comparer.Equals($directory, $workspace)) {
            if (-not $owner -and $byDirectory.ContainsKey($directory)) { $owner = $byDirectory[$directory] }
            $directory = Get-PathPart $directory -Part Parent
        }
        if (-not $directory) { continue }
        if (-not $owner -or ((Get-PathPart $path) -eq 'package.json' -and -not $comparer.Equals($path, $owner.ManifestPath))) {
            Write-Verbose "Selecting all workspace members: no exact package owner for '$($change.Path)'."
            return $packages
        }
        if (-not $owner.Name) { throw "Cannot select dependents of an unnamed package: $($owner.ManifestPath)" }
        $null = $seeds.Add($owner.Name)
    }
    if ($seeds.Count) {
        $affected = @(Get-PnpmWorkspacePackage $workspace -WithDependentsOf @($seeds))
        foreach ($seed in $seeds) {
            if ($seed -cnotin $affected.Name) { throw "pnpm did not select changed package '$seed'." }
        }
        $affected
    }
}
