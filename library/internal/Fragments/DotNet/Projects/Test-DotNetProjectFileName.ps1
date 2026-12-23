function Test-DotNetProjectFileName {
    [CmdletBinding()]
    [OutputType([bool])]
    param(
        [Parameter(Mandatory, Position = 0, ValueFromPipeline)][string]$Path,
        [switch]$IncludeGeneric
    )

    begin { $extensions = @(Get-DotNetProjectExtension -IncludeGeneric:$IncludeGeneric) }
    process {
        (Get-PathPart $Path -Part Extension -PreserveTrailingSeparator) -in $extensions
    }
}
