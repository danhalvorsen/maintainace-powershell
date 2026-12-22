function Test-GitChangedDotNetProject {
    [CmdletBinding(SupportsShouldProcess, DefaultParameterSetName = 'Working')]
    param(
        [string]$RepositoryPath = '.',
        [Parameter(Mandatory, ParameterSetName = 'Branch')][ValidateNotNullOrWhiteSpace()][string]$BaseBranch,
        [Parameter(ParameterSetName = 'Staged')][switch]$StagedOnly,
        [Parameter(ParameterSetName = 'Unstaged')][switch]$UnstagedOnly,
        [switch]$NoRestore,
        [switch]$DependentTests
    )

    $root = Get-GitRoot $RepositoryPath
    $query = @{ RepositoryPath = $root }
    foreach ($key in 'BaseBranch','StagedOnly','UnstagedOnly') {
        if ($PSBoundParameters.ContainsKey($key)) { $query[$key] = $PSBoundParameters[$key] }
    }
    Push-Location -LiteralPath $root
    try {
        $changes = @(Get-GitChange @query)
        $files = if ($DependentTests) {
            $owners = @(foreach ($change in $changes) {
                if ((Get-PathPart $change.Path -Part Extension) -in '.csproj','.fsproj','.vbproj','.proj') {
                    Join-Path $root $change.Path
                } else {
                    $change | Resolve-GitProject -Type DotNet | ForEach-Object { Join-Path $root $_.ProjectFile }
                }
            })
            if ($owners.Count) {
                Find-DependentDotNetTestProject -ChangedProject $owners -CandidateProject @(Get-GitDotNetProjectFile $root)
            }
        } else {
            $changes | Resolve-GitProject -Type DotNet | ForEach-Object { Join-Path $root $_.ProjectFile }
        }
        foreach ($file in $files) {
            if ($PSCmdlet.ShouldProcess($file, 'Run dotnet test')) {
                Test-DotNetProject -Project $file -NoRestore:$NoRestore -Confirm:$false -Verbose:($VerbosePreference -eq 'Continue')
            }
        }
    } finally { Pop-Location }
}
