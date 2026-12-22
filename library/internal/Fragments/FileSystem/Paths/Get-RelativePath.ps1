function Get-RelativePath {
    [CmdletBinding()]
    param(
        [Parameter(Mandatory)][string]$Root,
        [Parameter(Mandatory)][string]$Path,
        [switch]$RejectLinks
    )
    $directory = Get-Path $Root -Existing
    $file = Get-Path $Path -Existing
    $relative = (Resolve-ContainedPath -Root $directory -Path $file).RelativePath
    if ($relative -eq '.') {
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
