function Get-FragmentRelativePath {
    [CmdletBinding()]
    param(
        [Parameter(Mandatory)][string]$Root,
        [Parameter(Mandatory)][string]$Path,
        [switch]$RejectLinks
    )
    $directory = Get-FragmentPath $Root -Existing
    $file = Get-FragmentPath $Path -Existing
    $relative = [IO.Path]::GetRelativePath($directory, $file)
    if ($relative -eq '.' -or [IO.Path]::IsPathRooted($relative) -or
        ($relative -split '[\\/]')[0] -eq '..') {
        throw "Path is not contained in root '$directory': $file"
    }
    $normalized = $relative.Replace([IO.Path]::DirectorySeparatorChar, '/')
    if ($RejectLinks) {
        $current = $directory
        foreach ($segment in @('') + ($normalized -split '/')) {
            if ($segment) { $current = Join-Path $current $segment }
            if ((Get-Item -LiteralPath $current -Force -ErrorAction Stop).Attributes -band [IO.FileAttributes]::ReparsePoint) {
                throw "Linked path: $current"
            }
        }
    }
    $normalized
}
