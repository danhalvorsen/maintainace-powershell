function Test-GitChangedDotNetProject {
    [CmdletBinding(SupportsShouldProcess, DefaultParameterSetName = 'Working')]
    param(
        [string]$RepositoryPath = '.',
        [Parameter(Mandatory, ParameterSetName = 'Branch')][ValidateNotNullOrWhiteSpace()][string]$BaseBranch,
        [Parameter(ParameterSetName = 'Staged')][switch]$StagedOnly,
        [Parameter(ParameterSetName = 'Unstaged')][switch]$UnstagedOnly,
        [switch]$NoRestore,
        [switch]$DependentTests,
        [ValidateSet('quiet', 'minimal', 'normal', 'detailed', 'diagnostic')][string]$Verbosity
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
            $owners = @(Get-GitChangedDotNetProjectPath -RepositoryPath $root -Changes $changes)
            if ($owners.Count) {
                Find-DependentDotNetTestProject -ChangedProject $owners -CandidateProject @(Get-GitDotNetProjectFile $root)
            }
        } else {
            $changes | Resolve-GitProject -Type DotNet | ForEach-Object { Join-Path $root $_.ProjectFile }
        }
        foreach ($file in $files) {
            if ($PSCmdlet.ShouldProcess($file, 'Run dotnet test')) {
                $test = @{
                    Project = $file
                    NoRestore = $NoRestore
                    Confirm = $false
                    Verbose = ($VerbosePreference -eq 'Continue')
                }
                if ($PSBoundParameters.ContainsKey('Verbosity')) { $test.Verbosity = $Verbosity }
                Test-DotNetProject @test
            }
        }
    } finally { Pop-Location }
}
