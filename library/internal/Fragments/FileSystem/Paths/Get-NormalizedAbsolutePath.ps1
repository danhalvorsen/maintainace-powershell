function Get-NormalizedAbsolutePath {
    [CmdletBinding()]
    [OutputType([string])]
    param([Parameter(Mandatory, Position = 0, ValueFromPipeline)][string]$Path)

    process {
        if (-not [IO.Path]::IsPathFullyQualified($Path)) { throw "Expected a fully qualified filesystem path: $Path" }
        [IO.Path]::TrimEndingDirectorySeparator([IO.Path]::GetFullPath($Path))
    }
}
