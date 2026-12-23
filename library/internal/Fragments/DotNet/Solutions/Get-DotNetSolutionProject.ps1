function Get-DotNetSolutionProject {
    [CmdletBinding()]
    param(
        [Parameter(Mandatory, Position = 0, ValueFromPipeline)][string]$Solution,
        [string]$Query = '*'
    )

    process {
        $path = Get-Solution $Solution
        $directory = Get-PathPart $path -Part Parent
        $result = Invoke-NativeCommand -Verbose:($VerbosePreference -eq 'Continue') -Command dotnet -Arguments @('sln', $path, 'list')
        $result | Where-Object { $_ -match '\.[^\\/]*proj$' } |
            ForEach-Object { Resolve-PathFromBase $directory $_.Trim() } |
            Where-Object { $_ -like $Query } |
            Sort-Object -CaseSensitive
    }
}
