function Get-NewOutputPath {
    [CmdletBinding()]
    param([Parameter(Mandatory)][string]$Path, [string]$Extension)

    $full = Get-Path $Path
    if (Test-FileSystemPath $full) { throw "Export destination already exists: $full" }
    if (-not (Test-FileSystemPath ([IO.Path]::GetDirectoryName($full)) -Kind Folder)) {
        throw "Export destination requires an existing parent directory: $full"
    }
    if ($Extension -and [IO.Path]::GetExtension($full) -ne $Extension) {
        throw "Expected a $Extension destination: $full"
    }
    $full
}
