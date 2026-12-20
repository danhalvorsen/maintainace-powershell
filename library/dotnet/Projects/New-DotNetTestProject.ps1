#requires -Version 7.5
[CmdletBinding(SupportsShouldProcess)]
param(
    [Parameter(ValueFromPipeline)][string]$Path = (Get-Location).ProviderPath,
    [string]$AssertionVersion = '9.6.0',
    [switch]$SkipTest
)

begin {
    $ErrorActionPreference = 'Stop'
    Import-Module (Join-Path $PSScriptRoot '../../internal/Fragment.psm1') -Verbose:$false -ErrorAction Stop
}

process {
    $folder = Get-FragmentPath $Path
    $projectName = [IO.Path]::GetFileName([IO.Path]::TrimEndingDirectorySeparator($folder))
    $target = Join-Path $folder "$projectName.csproj"
    if ([IO.File]::Exists($target)) {
        Write-Verbose "Preserved existing test project; use maintenance fragments to change dependencies: $target"
        $target
    } elseif ($PSCmdlet.ShouldProcess($target, 'Create xUnit project with AwesomeAssertions')) {
        $verbose = $VerbosePreference -eq 'Continue'
        $project = & (Join-Path $PSScriptRoot 'New-DotNetProject.ps1') -Path $folder -Type xunit -Verbose:$verbose
        $project = $project | & (Join-Path $PSScriptRoot 'Nuget/Add-NuGetPackage.ps1') `
            -PackageName AwesomeAssertions -Version $AssertionVersion -Verbose:$verbose
        if (-not $SkipTest) {
            $project = $project | & (Join-Path $PSScriptRoot 'Test-DotNetProject.ps1') -Verbose:$verbose
        }
        $project
    }
}
