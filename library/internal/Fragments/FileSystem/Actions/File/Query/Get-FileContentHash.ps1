function Get-FileContentHash {
    [CmdletBinding()]
    param(
        [Parameter(Mandatory, Position = 0, ValueFromPipeline)][ValidateNotNullOrEmpty()][string]$Path,
        [ValidateSet('SHA1', 'SHA256', 'SHA384', 'SHA512', 'MD5')][string]$Algorithm = 'SHA256'
    )

    process {
        $full = Get-Path $Path -Existing
        if (-not [IO.File]::Exists($full)) {
            if (Test-Path -LiteralPath $full) { throw "Wrong path type: $full" }
            throw "File not found: $full"
        }
        Get-FileHash -LiteralPath $full -Algorithm $Algorithm
    }
}
