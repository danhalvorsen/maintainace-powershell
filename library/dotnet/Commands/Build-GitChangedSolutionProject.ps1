function Build-GitChangedSolutionProject {
    [CmdletBinding(SupportsShouldProcess, DefaultParameterSetName = 'Working')]
    param(
        [Parameter(Mandatory, Position = 0)][string]$Solution,
        [Parameter(Mandatory, ParameterSetName = 'Branch')][ValidateNotNullOrWhiteSpace()][string]$BaseBranch,
        [Parameter(ParameterSetName = 'Staged')][switch]$StagedOnly,
        [Parameter(ParameterSetName = 'Unstaged')][switch]$UnstagedOnly,
        [switch]$NoRestore,
        [switch]$NoDependencies
    )

    $path = Get-Solution $Solution
    $directory = Get-PathPart $path -Part Parent
    $root = Get-GitRoot $directory
    $query = @{ RepositoryPath = $root }
    foreach ($key in 'BaseBranch','StagedOnly','UnstagedOnly') {
        if ($PSBoundParameters.ContainsKey($key)) { $query[$key] = $PSBoundParameters[$key] }
    }
    Push-Location -LiteralPath $directory
    try {
        $changes = @(Get-GitChange @query)
        if (-not $changes.Count) { return }
        $comparer = if ($IsWindows) { [StringComparer]::OrdinalIgnoreCase } else { [StringComparer]::Ordinal }
        $shared = $changes | Where-Object {
            (Get-PathPart $_.Path -Part Extension) -in '.props','.targets' -or
            (Get-PathPart $_.Path) -in 'global.json','NuGet.Config' -or
            $comparer.Equals((Get-Path (Join-Path $root $_.Path)), $path)
        } | Select-Object -First 1
        if (-not $shared) {
            $files = @(Get-GitChangedDotNetProjectPath -RepositoryPath $root -Changes $changes)
            if (-not $files.Count) { return }
        }
        $members = [Collections.Generic.HashSet[string]]::new($comparer)
        Get-DotNetSolutionProject -Solution $path | ForEach-Object { $null = $members.Add($_) }
        if ($shared) {
            Write-Verbose "Building all solution members because '$($shared.Path)' changed."
            $files = @($members | Sort-Object -CaseSensitive)
        }
        $build = Join-Path $PSScriptRoot '../Projects/Build-DotNetProject.ps1'
        foreach ($file in $files) {
            if ($members.Contains($file) -and $PSCmdlet.ShouldProcess($file, 'Build changed solution project')) {
                & $build -Project $file -NoRestore:$NoRestore -NoDependencies:$NoDependencies -Confirm:$false -Verbose:($VerbosePreference -eq 'Continue')
            }
        }
    } finally { Pop-Location }
}
