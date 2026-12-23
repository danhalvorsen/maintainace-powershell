function Get-DotNetProjectReference {
    [CmdletBinding()]
    param(
        [Parameter(Mandatory, Position = 0, ValueFromPipeline)][string]$Project
    )

    process {
        $path = Get-Project $Project
        $directory = Get-PathPart $path -Part Parent
        $result = Invoke-NativeCommand -Verbose:($VerbosePreference -eq 'Continue') -Command dotnet -Arguments @('reference', 'list', '--project', $path)
        $result | Where-Object { $_ -match '\.[^\\/]*proj$' } |
            ForEach-Object { Resolve-PathFromBase $directory $_.Trim() }
    }
}
