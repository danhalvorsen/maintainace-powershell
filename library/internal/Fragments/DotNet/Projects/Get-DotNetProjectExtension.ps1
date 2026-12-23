function Get-DotNetProjectExtension {
    [CmdletBinding()]
    [OutputType([string])]
    param([switch]$IncludeGeneric)

    '.csproj', '.fsproj', '.vbproj'
    if ($IncludeGeneric) { '.proj' }
}
